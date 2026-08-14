# Lovable 09 · Tracking de eventos, formularios conectados y admin de leads

**Herramienta:** Lovable (chat)
**Historias:** EP4-01 (registrar vistas), EP4-02 (WhatsApp con mensaje precargado), EP4-03 (contacto telefónico), EP4-04 (formulario de contacto), EP4-05 (formulario de blindaje — conecta el que quedó pendiente en `lovable/08`), EP4-06 (tabla de leads), EP4-07 (estado y notas del lead), EP4-11 (honeypot en frontend — la mitad que sí vive en Lovable)
**Depende de:** `lovable/06`, `07`, `08` (páginas y formularios ya existen), `supabase/07` (funciones `track_event`/`submit_lead` ya desplegadas y verificadas).
**Bloquea:** `lovable/10` (el dashboard lee estos mismos eventos), `claude-code/03` (el rate limit de borde protege estos mismos endpoints — debe existir antes del lanzamiento real, aunque puede probarse después).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-4-leads-crm.md (EP4-01 a EP4-07, EP4-11) y
E2-prediseno-interfaz.md (A7). Las funciones RPC submit_lead y
track_event ya existen y están verificadas en el proyecto Supabase
(supabase/07 y supabase/10). Este prompt conecta el frontend a esas
funciones — no reimplementes su lógica de deduplicación, honeypot o
validación de consentimiento en el cliente; eso ya es responsabilidad
del servidor. El cliente solo debe llamar bien y dar buen feedback.
```

## Prompt

```
**Vistas de ficha (EP4-01)**:
- Al cargar una ficha de vehículo, llama a `track_event('page_view',
  vehicleId, ..., sessionId, referrer, path)` de forma asíncrona, sin
  bloquear el renderizado ni afectar el LCP medido en EP3-15.
- Usa `sessionStorage` para el `session_id` (no cookies persistentes ni
  identificadores de terceros — S11). Genera un id de sesión si no
  existe uno, con duración de la pestaña/sesión del navegador.
- No dupliques la deduplicación de 30 minutos en el cliente — ya la
  hace `track_event` en el servidor. El cliente solo llama una vez por
  carga de página.

**WhatsApp con mensaje precargado (EP4-02)**:
- Enlace `wa.me/{whatsapp_number}` (de site_settings, sin el
  `whatsapp_override` por vehículo — existe en BD pero sin UI en MVP,
  D13) con texto precargado: marca, modelo, año y URL de la ficha. Si
  la unidad está apartada, el texto lo menciona.
- Llama a `track_event('whatsapp_click', vehicleId, ...)` ANTES de
  abrir el enlace, sin retraso perceptible para el usuario (dispara la
  llamada y abre el enlace casi en paralelo, no esperes la respuesta
  del servidor para navegar).
- En escritorio abre WhatsApp Web; en móvil, la app (usa el formato de
  enlace `wa.me` estándar, que ya resuelve esto por plataforma).

**Contacto telefónico (EP4-03)**:
- Enlace `tel:` que dispara `track_event('phone_click', vehicleId, ...)`
  antes de navegar. En escritorio (donde `tel:` sirve de poco), muestra
  el número en pantalla y el clic sigue contando igual.

**Formulario de contacto (EP4-04)** — conecta el que quedó pendiente en
`lovable/08`:
- Campos: nombre, teléfono, correo, mensaje, vehículo de interés
  precargado si viene de una ficha.
- Checkbox de consentimiento obligatorio con enlace al aviso de
  privacidad — sin marcar, el botón de enviar permanece deshabilitado
  (feedback inmediato en cliente, aunque el servidor también lo exige).
- Honeypot (EP4-11): agrega un campo oculto (visualmente oculto, no
  `display:none` fácil de detectar por bots simples — usa una técnica
  estándar de accesibilidad para ocultarlo de humanos sin ocultarlo del
  DOM) que se envía como `p_honeypot` a `submit_lead`. Un bot que lo
  rellena recibe la misma confirmación de éxito que un envío legítimo
  (el descarte es silencioso del lado del servidor — no reveles nada
  distinto en el cliente).
- Al enviar, llama `submit_lead(p_source='contacto', ...)`. Muestra
  confirmación visible con tiempo de respuesta esperado. Validación en
  cliente Y confía en la del servidor (si el servidor rechaza por
  `leads_contact_rule`, muestra el error real, no un mensaje genérico).

**Formulario de blindaje (EP4-05)** — conecta el que quedó pendiente en
`lovable/08`:
- Mismo patrón de honeypot que EP4-04.
- Llama `submit_lead(p_source='servicio', p_service=serviceId,
  p_extra={...campos de S3 estructurados...}, ...)` — los campos
  adicionales van estructurados en `p_extra` (jsonb), NUNCA
  concatenados como texto libre dentro de `message`.

**Tabla de leads (EP4-06, A7)**:
- Columnas: fecha, nombre, teléfono, correo, origen (inventario/
  servicio/contacto general), vehículo, estado.
- Filtros: estado, origen, rango de fechas, vehículo. Buscador: nombre,
  teléfono, correo.
- Los leads en estado 'nuevo' llevan un punto visual distintivo sin
  necesidad de filtrar.
- Ordenado por fecha descendente por default. Contador de leads del mes
  en curso arriba de la tabla.
- Botón "Exportar CSV" (se completa en `lovable/10` junto al reporte
  mensual, pero deja el botón conectado si el alcance de este prompt lo
  permite).

**Estado y notas del lead (EP4-07)**:
- Estados: nuevo, contactado, cerrado — sin pipeline adicional (D11).
  Cambiar estado desde la propia fila de la tabla (selector), sin abrir
  el detalle.
- Cajón lateral de detalle: datos completos, mensaje original, campos
  del servicio si es solicitud de blindaje (leídos de `extra`),
  vehículo de interés con enlace a su ficha, selector de estado, notas
  acumulativas con fecha y autor (INSERT en `lead_notes`, nunca
  edición/borrado de notas existentes). Botón de WhatsApp que abre la
  conversación con ese teléfono.
- Estado vacío: "Aún no hay leads. Aparecerán aquí cuando alguien llene
  un formulario del sitio." con enlace al panel para ver vistas e
  intenciones mientras tanto.
```

## Qué NO hacer

- No relees la fila insertada después de llamar a `submit_lead` o `track_event` para "confirmar" — ninguna de las dos funciones expone `SELECT` al rol anónimo (por diseño, `supabase/07`); confía en que la función no lanzó excepción y muestra la confirmación basada en eso.
- No dupliques en el cliente la lógica de deduplicación de `page_view`, el honeypot del lado servidor, o la validación de consentimiento — ya existen en `submit_lead`/`track_event`; el cliente da feedback rápido, pero la fuente de verdad es el servidor.
- No mezcles los campos de S3 (blindaje) dentro del campo `message` de texto libre — deben ir estructurados en `extra` (jsonb) para que EP4-05 los pueda mostrar por separado en el detalle del lead.
- No permitas editar o borrar una nota de `lead_notes` ya guardada — son acumulativas por diseño (D11), como un log.

## Criterio de terminado

- Ver una ficha registra un `page_view` deduplicado por sesión (verificable: recargar la misma ficha dentro de 30 minutos no crea un segundo evento).
- Los clics de WhatsApp y teléfono registran su evento antes de abrir el enlace correspondiente, sin retraso perceptible.
- Ambos formularios (contacto y blindaje) crean un lead con su evento asociado, respetan el honeypot en silencio, y muestran el error real si el servidor rechaza el envío.
- La tabla y el detalle de leads permiten filtrar, cambiar estado y agregar notas acumulativas, con el estado vacío correcto cuando no hay leads todavía.
