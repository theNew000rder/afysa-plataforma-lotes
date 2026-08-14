# Supabase 01 · Provisión del proyecto

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP1-01 (parcial: instancia operativa), EP1-04 (sesión, rate limit de login), EP1-05 (recuperar contraseña)
**Depende de:** nada — es el primer paso de todo el proyecto.
**Bloquea:** todo lo demás en `supabase/`, y `lovable/01`.

---

## Contexto para pegar en Claude Code

```
Actúo como operador de plataforma de AFYSA, piloto de una plataforma
white-label para lotes de autos seminuevos. Vamos a provisionar el
backend en un proyecto Supabase autogestionado (NO Lovable Cloud): este
proyecto se administra por completo con el Supabase MCP desde Claude
Code, y Lovable se conectará después como cliente externo (URL + anon
key), nunca como dueño del proyecto.

Fase A del producto: un proyecto Supabase por tenant. Este es el
proyecto del tenant AFYSA.
```

## Prompt

```
Usando el Supabase MCP:

1. Crea (o confirma que ya existe) un proyecto Supabase nuevo para el
   tenant AFYSA, en la región más cercana a México disponible en el plan.
   Nombra el proyecto de forma reconocible (ej. "afysa-prod" o
   "afysa-plataforma-lotes").
2. Habilita las extensiones `pgcrypto` y `unaccent` (las usa
   `E3-schema.sql` para `gen_random_uuid()` y `slugify()`).
3. Configura Auth:
   - Proveedor: correo + contraseña únicamente. Sin OAuth social, sin
     magic link (no están en ninguna historia de E1).
   - Confirmación de correo: activada para altas de `tenant_users`.
   - Expiración de sesión por inactividad: 12 horas (EP1-04).
   - Enlace de recuperación de contraseña: caducidad de 60 minutos
     (EP1-05). Al restablecer, cerrar las demás sesiones activas
     (revisa si el plan de Supabase Auth soporta invalidar sesiones
     existentes al cambiar contraseña; si no lo soporta nativamente,
     dilo explícitamente para resolverlo en la Edge Function de EP1-05
     en vez de asumir que ya está cubierto).
   - Rate limit de intentos de login: 5 fallidos por IP en 15 minutos
     (EP1-04). Configúralo en las opciones de rate limiting de Auth: si
     el valor exacto no es configurable a este grado de detalle, usa el
     límite más cercano disponible y anótalo como diferencia a resolver
     en el frontend (Lovable) o en una Edge Function.
   - Plantillas de correo (confirmación, recuperación de contraseña) en
     español, con el nombre "AFYSA" como remitente hasta que exista
     branding multi-tenant (fase B).
4. Guarda de forma seteable (no hardcodeada en ningún archivo del
   repo) la URL del proyecto y las claves `anon` y `service_role`.
   La `service_role` NUNCA se pega en Lovable ni en el frontend: solo la
   usan las Edge Functions y el propio Claude Code.
5. Confirma con un resumen: URL del proyecto, extensiones activas,
   configuración de Auth aplicada, y qué puntos de la lista anterior no
   fueron configurables desde el MCP/dashboard y requieren una Edge
   Function o ajuste manual.
```

## Qué NO hacer

- No actives Lovable Cloud en ningún momento del proyecto; el proyecto vive únicamente en el dashboard/organización de Supabase.
- No captures la `service_role key` en ningún archivo versionado ni la compartas con Lovable.
- No agregues proveedores de autenticación (Google, magic link, etc.) que no estén en ninguna historia — es alcance no pedido.

## Criterio de terminado

- El proyecto Supabase existe, con `pgcrypto` y `unaccent` habilitadas.
- Auth está configurado con correo/contraseña, expiración de sesión de 12 h y plantillas en español.
- Existe un resumen escrito de qué configuración de rate limiting y de invalidación de sesiones se logró desde Supabase y qué queda pendiente para Edge Functions o frontend.
- La URL del proyecto y las claves están disponibles para los siguientes prompts, pero la `service_role key` no está expuesta fuera de un lugar seguro (variables de entorno de las Edge Functions).
