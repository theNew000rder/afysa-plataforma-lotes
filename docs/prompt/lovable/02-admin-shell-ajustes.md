# Lovable 02 · Shell del admin, ajustes, identidad y estado del tenant

**Herramienta:** Lovable (chat)
**Historias:** EP1-01 (UI de alta de tenant, para el operador), EP1-02 (suspender/reactivar, página de mantenimiento 503), EP1-06 (ajustes del sitio), EP1-07 (logo y favicon), EP1-08 (activar módulo de servicios especiales), EP1-10 (aviso de privacidad editable), EP1-11 (saldo de créditos visible)
**Depende de:** `lovable/01`, `supabase/06` (site_settings, services).
**Bloquea:** `lovable/03` en adelante (todas las pantallas de admin viven dentro de este shell).

---

## Contexto para pegar en Lovable

```
Adjunto E2-prediseno-interfaz.md (sección "PARTE B", A0-A1, A10, A11) y
E2-wireframes.html. Vamos a construir la estructura general del panel
de administración (sidebar + área de trabajo) y las pantallas de
Ajustes y Créditos AI. Recuerda D9: ninguna pantalla de este panel
tiene controles de color, tipografía, espaciado ni layout.
```

## Prompt

```
1. Construye el shell del admin: sidebar fijo de 240px en escritorio,
   colapsado en cajón lateral en móvil, con el orden exacto de §6 /
   E2-prediseno-interfaz.md:
   Panel · Inventario (Categorías, Vehículos) · Contenido (Nosotros,
   Contacto, Servicios especiales — solo si tenants.services_enabled
   es true) · Leads · Ajustes · Créditos AI · usuario/Cerrar sesión.
   NO incluyas ninguna entrada de "Diseño" o "Apariencia".
2. Pantalla de Ajustes (EP1-06), en pestañas según A10:
   - Sitio: nombre, título y descripción SEO por default, logo claro,
     logo oscuro, favicon (EP1-07 — sube a Supabase Storage al bucket
     correspondiente, valida formatos SVG/PNG con transparencia y
     tamaño mínimo).
   - Contacto: WhatsApp único (validado en formato E.164, obligatorio
     para poder pasar a 'activo'), teléfonos, correo, horarios por día
     (con casilla "cerrado"), dirección, coordenadas (mapa para
     arrastrar el marcador), redes sociales.
   - Legal: aviso de privacidad editable, con plantilla precargada con
     los datos del tenant sustituidos automáticamente, y fecha de
     última actualización visible (EP1-10). Aviso visible en el propio
     admin de que el texto final es responsabilidad legal del cliente.
   - Cuentas: reutiliza la UI de invitar/desactivar de lovable/01 aquí
     si no quedó ya integrada en el shell.
   - Guardar sin WhatsApp: posible en estado 'borrador', bloqueado en
     'activo' (usa la función `tenant_activation_checklist` de
     supabase/06 si existe, para mostrar exactamente qué falta).
3. Toggle de módulo de Servicios especiales (EP1-08): visible solo para
   el operador de plataforma (no para el admin del tenant — revisa si
   esta pantalla debe estar en una vista distinta reservada al
   operador, ya que EP1-08 dice "como operador quiero encender o
   apagar el módulo", no el admin del tenant).
4. Pantalla de Créditos AI (A11, EP1-11): saldo grande arriba, consumo
   del mes, tabla de movimientos (fecha, operación, vehículo, usuario,
   créditos, saldo resultante) leyendo de `ai_credit_usage`, con las
   reposiciones (`kind = 'refund'`) marcadas con su motivo. Botón
   "Solicitar más créditos" que abre WhatsApp con el operador — el
   admin NUNCA se autoasigna créditos (la política RLS de
   `credits_usage_insert` ya lo impide del lado de la base; el botón
   solo debe reflejar esa realidad, no intentar un flujo de autoservicio).
5. Página de mantenimiento (EP1-02, A9 wireframe P9): cuando
   `tenants.status = 'suspendido'`, el sitio público responde con una
   página estática de mantenimiento (HTTP 503 con `Retry-After` —
   confirma si el hosting de Lovable te permite fijar el código de
   estado HTTP; si no, documenta la limitación explícitamente en vez de
   servir un 200 disfrazado de mantenimiento). El admin puede iniciar
   sesión pero ve un aviso bloqueante en vez del panel, sin exponer el
   motivo de la suspensión.
```

## Qué NO hacer

- No agregues ningún control de color, tipografía o layout a Ajustes "porque el cliente lo va a pedir" — D9 es una decisión cerrada; si el cliente lo pide, es un cambio de alcance que se resuelve fuera de este prompt, no colándolo aquí.
- No permitas que el admin del tenant vea o cambie el toggle de servicios especiales si esa acción es exclusiva del operador (EP1-08) — verifica el rol antes de mostrar el control, no solo ocultes el botón con CSS.
- No sirvas la página de mantenimiento con un código 200 ni con un 404 — EP1-02 es explícito en que debe ser 503 con `Retry-After`, porque un 404 prolongado desindexa el sitio.

## Criterio de terminado

- El shell del admin existe con el orden exacto del sidebar y sin ninguna entrada de diseño.
- Ajustes, Créditos AI y la página de mantenimiento funcionan según los criterios de aceptación citados arriba.
- Guardar sin WhatsApp está bloqueado en tenants activos y permitido en borrador, verificado manualmente.
- Cualquier limitación técnica del hosting de Lovable respecto al código HTTP 503 quedó documentada, no oculta.
