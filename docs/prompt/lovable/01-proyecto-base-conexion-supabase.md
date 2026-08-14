# Lovable 01 · Proyecto base, conexión a Supabase externo y autenticación

**Herramienta:** Lovable (chat)
**Historias:** EP1-01 (parcial: UI de alta de tenant queda para `02`, aquí solo la base técnica), EP1-03 (cuentas del tenant, UI de invitación), EP1-04 (login en ruta no obvia), EP1-05 (recuperar contraseña)
**Depende de:** `supabase/10-verificacion.md` completo — **no empieces en Lovable sin el proyecto Supabase verificado.**
**Bloquea:** todo lo demás en `lovable/`.

---

## Contexto para pegar en Lovable

```
Voy a construir el panel de administración y el sitio público de una
plataforma white-label para lotes de autos seminuevos (piloto: AFYSA).
El backend NO se crea desde Lovable Cloud: ya existe un proyecto
Supabase externo, provisionado y migrado por fuera, con schema,
RLS, funciones RPC (submit_lead, track_event) y Storage ya listos.

Voy a conectar este proyecto usando la integración nativa "Connect
Supabase" de Lovable con la URL del proyecto y la anon key — NO uses
Lovable Cloud ni generes un proyecto Supabase nuevo desde Lovable.
```

## Prompt

```
1. Crea el proyecto base en React + Vite + Tailwind (o el stack default
   de Lovable) para el sitio de AFYSA.
2. Conecta el proyecto Supabase EXISTENTE mediante la integración
   nativa de Lovable para Supabase externo, usando la URL del proyecto
   y la anon key que te voy a proporcionar. No actives Lovable Cloud,
   no generes un backend nuevo, no crees tablas desde aquí — el schema
   ya existe y lo administra un proceso aparte (Claude Code + Supabase
   MCP). Si en algún punto Lovable sugiere "usar Lovable Cloud para
   simplificar", recházalo explícitames: es una decisión de arquitectura
   ya tomada, no una preferencia de comodidad.
3. Implementa autenticación con Supabase Auth (correo + contraseña,
   ya configurado del lado del proyecto): pantalla de login, "olvidé mi
   contraseña" (EP1-05: enlace de un solo uso, mensaje de "correo
   enviado" idéntico exista o no la cuenta), y manejo de sesión en el
   cliente.
4. La ruta de login NO es `/login` ni `/admin`: léela de
   `site_settings.admin_login_path` para el tenant actual (en fase A
   hay un solo tenant, pero no hardcodees el valor — resuélvelo desde
   la tabla). Sin ningún enlace hacia ella desde ninguna página pública
   ni desde el footer (D4).
5. La página de login lleva `<meta name="robots"
   content="noindex,nofollow">` y debe quedar excluida del sitemap que
   se construye en lovable/07 (déjalo anotado para no olvidarlo ahí).
6. Error de login genérico: "Correo o contraseña incorrectos" — nunca
   reveles si la cuenta existe o no, ni en el login ni en "olvidé mi
   contraseña".
7. Sesión expira por inactividad a las 12 horas (ya configurado en el
   proyecto Supabase; verifica que el cliente respete ese tiempo y
   redirija a login al expirar, sin quedarse en un estado colgado).
8. UI de cuentas del tenant (EP1-03): invitar por correo (usa el flujo
   de invitación de Supabase Auth, el operador nunca ve ni define la
   contraseña del invitado), lista de cuentas del tenant con
   activar/desactivar (desactivar quita acceso pero conserva el
   historial de acciones de esa cuenta — no borres la fila de
   tenant_users, usa is_active).
```

## Qué NO hacer

- No aceptes que Lovable active Lovable Cloud "para que sea más fácil probar" en ningún momento del proyecto — es la decisión de arquitectura de este documento, no negociable prompt a prompt.
- No hardcodees la ruta de login como una constante en el código ("/panel-afysa-2026") — debe leerse de `site_settings.admin_login_path` para que cada tenant clonado tenga la suya sin tocar código (D3, D4).
- No implementes un flujo de "registro" público de cuentas — no existe esa historia; las cuentas se crean únicamente por invitación del operador.
- No muestres mensajes de error distintos entre "correo no existe" y "contraseña incorrecta" en ningún formulario de autenticación.

## Criterio de terminado

- El proyecto Lovable está conectado al proyecto Supabase externo (verificable: las consultas de prueba devuelven datos reales del schema ya creado, no un backend vacío de Lovable Cloud).
- Login, recuperación de contraseña y expiración de sesión funcionan según los criterios de EP1-04/EP1-05.
- La ruta de login es dinámica (leída de `site_settings`), no indexable, y sin ningún enlace público hacia ella.
- Un operador puede invitar y desactivar cuentas del tenant desde la UI.
