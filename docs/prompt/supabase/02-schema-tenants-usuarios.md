# Supabase 02 · Tenants, cuentas y funciones auxiliares

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP1-01 (alta de tenant), EP1-02 (suspender/reactivar), EP1-03 (cuentas del tenant), EP1-04 (login, vía RLS + `current_tenant_id()`), EP1-05 (recuperar contraseña, vía Auth ya configurado en `01`)
**Depende de:** `supabase/01`.
**Bloquea:** todo lo demás — `current_tenant_id()`, `is_platform_operator()` y `tenant_is_live()` son la base de cada política RLS posterior.

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (secciones 1 y 2) y E1-epica-1-plataforma-base.md.
Vamos a crear, vía Supabase MCP, las tablas de tenants y usuarios y las
tres funciones de las que depende toda la RLS del resto del esquema:
current_tenant_id(), is_platform_operator() y tenant_is_live(). Esta es
la migración fundacional: nada más se construye sin esto.
```

## Prompt

```
Usando el Supabase MCP, ejecuta como migración versionada (no como SQL
suelto de una sola vez: usa el flujo de migraciones del MCP para que
quede en el historial del proyecto) el contenido de las secciones 1 y 2
de E3-schema.sql:

1. Tabla `tenants` (slug único con el CHECK de formato, status
   borrador/activo/suspendido, services_enabled, ai_credit_balance no
   negativo, low_credit_threshold).
2. Tabla `tenant_users` (referenciada a auth.users, role fijo en
   'admin', is_active) y su índice parcial `tenant_users_tenant_idx`.
3. Tabla `platform_operators`, separada de tenant_users a propósito
   (EP1-01: "operador de plataforma" nunca es una cuenta de un tenant).
4. Las tres funciones: current_tenant_id(), is_platform_operator(),
   tenant_is_live(p_tenant). Verifica que las tres queden como
   `security definer` y `set search_path = public` — sin esto, RLS
   sobre tenant_users se muerde la cola a sí misma.
5. Habilita RLS en tenants, tenant_users y platform_operators, y crea
   las políticas de la sección 11.1 de E3-schema.sql: tenants_admin_read,
   tenants_operator_write, tenant_users_read, tenant_users_self_update,
   tenant_users_operator_write, operators_self_read.
6. Inserta manualmente (con tu propio usuario de operador ya en
   auth.users) una fila en platform_operators para que quede al menos
   un operador con acceso, y documenta el paso porque no hay UI para
   esto en el MVP (EP1-01 dice "operador da de alta sin tocar SQL" para
   TENANTS, no implica que el primer operador se cree sin SQL).
7. Deja pendiente para EP1-01 en Lovable: el criterio "un tenant en
   borrador no sirve sitio público, y solo pasa a activo si tiene ≥1
   categoría, ≥1 vehículo publicado, WhatsApp y teléfono cargados". Esa
   validación de transición borrador→activo NO vive en una CHECK
   constraint (depende de otras tablas que aún no existen en este
   paso) — anótalo como pendiente para el prompt de `supabase/06`
   (site_settings) o como validación en el admin de Lovable, y dilo
   explícitamente en tu resumen final para que no se pierda.

Verifica al final, con una consulta de prueba, que:
- current_tenant_id() devuelve NULL para un usuario sin fila activa en
  tenant_users (no debe lanzar error).
- is_platform_operator() devuelve false para un tenant_user normal.
```

## Qué NO hacer

- No agregues roles adicionales a `tenant_users.role` — el CHECK debe seguir aceptando únicamente `'admin'` (S5, la columna existe para fase B, no para usarse ya).
- No crees una tabla de "invitaciones" nueva: EP1-03 usa el flujo estándar de invitación por correo de Supabase Auth (`inviteUserByEmail` o equivalente), no una tabla propia.
- No definas la regla de "borrador → activo" como una constraint SQL rígida si depende de tablas de otro prompt; documenta la dependencia en vez de improvisar una solución parcial.

## Criterio de terminado

- Las tres tablas y las tres funciones existen, versionadas como migración.
- Las 6 políticas de la sección 11.1 están activas y pasan esta prueba manual: un usuario autenticado sin fila en `tenant_users` no puede leer ninguna fila de `tenants`; un operador sí puede leer todas.
- Hay al menos un `platform_operators` funcional para continuar con los siguientes prompts.
- El pendiente de validación borrador→activo quedó documentado, no silenciado.
