# Supabase 04 · Vehículos, estados, categorías y slugs

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP2-02 (alta en pasos, vía columnas y constraints), EP2-05 (precio/visibilidad), EP2-06 (estado, publicación e historial), EP2-08 (destacados), EP2-09 (banderas de confianza y VIN — protección de columna), EP2-14 (consignación), EP3-04 (slug estable), EP3-08 (redirección de vendidos, vía `vehicle_slug_history`/trigger), EP3-09 (etiqueta apartado, vía `status`)
**Depende de:** `supabase/03`.
**Bloquea:** `supabase/05` (media referencia vehicles), `supabase/07` (leads/eventos referencian vehicles), todo `lovable/` de inventario y sitio público.

Esta es la migración más grande y la más sensible: aquí vive la regla dura de "los vehículos nunca se borran" (§7) y la protección de dos capas del VIN (D16).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql completo (secciones 5, 10.1-10.3, 11.4, 12) y
E1-epica-2-inventario.md + E1-epica-3-sitio-publico-seo.md. Vamos a
crear la tabla vehicles con todas sus reglas de negocio en la base de
datos (no solo en el frontend), su historial de estados, su historial
de slugs, y la doble protección del VIN.
```

## Prompt

```
Usando el Supabase MCP, en una nueva migración:

1. Crea la tabla `vehicles` completa como en la sección 5 de
   E3-schema.sql: los ~35 campos agrupados en identificación, mecánica,
   blindaje, comercial, contenido, legal/confianza y publicación/
   frescura, con sus tres constraints de coherencia
   (vehicles_price_rule, vehicles_armor_rule, vehicles_sold_rule) y el
   índice único vehicles_tenant_slug_uk.
2. Crea vehicle_slug_history (S14) y vehicle_categories con su índice
   parcial vehicle_categories_one_primary_uk que garantiza una sola
   categoría principal (es el destino del 301 al vender, D14).
3. Crea vehicle_status_history y su índice vsh_vehicle_idx.
4. Crea los 5 triggers de la sección 10:
   - `block_vehicle_delete` en BEFORE DELETE — lanza excepción siempre.
     Este es el mecanismo que hace irreversible el borrado (§7): no lo
     conviertas en un soft-delete con columna deleted_at, porque
     entonces "eliminar" sí existiría, solo que oculto — y el objetivo
     explícito es que no exista en absoluto.
   - `log_vehicle_status_insert` (AFTER INSERT) y
     `log_vehicle_status_update` (BEFORE UPDATE) — nota que están
     separados a propósito porque en el INSERT la fila del vehículo aún
     no existe cuando se dispara el BEFORE. Confirma que el de UPDATE
     también resuelve is_published/is_featured/sold_at al marcar
     'vendido', y reviewed_at en cualquier cambio de estado o primera
     publicación (esto es lo que hace medible el KPI 2 sin una acción
     extra del usuario, EP2-06).
   - `keep_old_slug` (AFTER UPDATE) — solo si el slug cambió,
     inserta en vehicle_slug_history con ON CONFLICT DO NOTHING.
   - `vehicles_touch` para updated_at.
5. Habilita RLS y crea las políticas de la sección 11.4:
   vehicles_admin, vehicles_public (el filtro textual de D14+C1/S7:
   tenant activo + is_published + status en disponible/apartado),
   vehicle_categories_admin/_public, vsh_admin (el historial es SOLO
   del admin — revela ventas y fechas), slug_history_public/_admin.
6. Aplica la protección de dos capas del VIN (sección 12): REVOKE ALL
   ON vehicles FROM anon, seguido del GRANT SELECT explícito de columnas
   que EXCLUYE vin, is_consignment, whatsapp_override, reviewed_at,
   reviewed_by, draft_started_at, sold_at, created_by, updated_by.
   Verifica columna por columna contra la lista de E3-schema.sql — un
   solo campo de más en el GRANT rompe D16.
7. Prueba de aceptación obligatoria antes de continuar (no la omitas
   ni la dejes para el prompt de verificación final):
   a. Intenta un DELETE sobre cualquier vehículo → debe fallar con el
      mensaje del trigger.
   b. Como rol `anon`, intenta `select vin from vehicles` sobre una fila
      pública → debe fallar por permiso de columna, no devolver NULL.
   c. Marca un vehículo de prueba como 'vendido' → confirma que
      is_published pasa a false, is_featured a false, sold_at se llena,
      y aparece una fila nueva en vehicle_status_history.
   d. Cambia el slug de un vehículo de prueba → confirma que el slug
      viejo aparece en vehicle_slug_history.
   Reporta el resultado de las 4 pruebas explícitamente.
```

## Qué NO hacer

- No implementes el borrado como soft-delete "por si acaso se necesita después" — el trigger debe rechazar el DELETE de forma dura, es la interpretación correcta de §7.
- No agregues `vin` (ni ninguna columna excluida) al GRANT de columnas "para no romper una consulta futura" — cualquier necesidad futura de mostrar algo del VIN es una decisión de producto nueva, no un ajuste de permisos por comodidad.
- No muevas la lógica de `sold_at`/`is_published`/`is_featured`/`reviewed_at` al frontend de Lovable "porque es más fácil de depurar ahí" — vivir en un trigger es lo que garantiza que ninguna vía de escritura (Lovable, un script, la consola de Supabase) pueda dejar el vehículo en un estado inconsistente.

## Criterio de terminado

- Las 4 tablas, los 5 triggers y las 7 políticas RLS existen y coinciden campo por campo con E3-schema.sql.
- Las 4 pruebas de aceptación del punto 7 pasaron y quedaron documentadas con su resultado real (no solo "debería funcionar").
- Un `SELECT *` anónimo sobre `vehicles` devuelve solo las columnas permitidas, nunca `vin`.
