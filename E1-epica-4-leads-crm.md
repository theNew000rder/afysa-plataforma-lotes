# E1 · Épica 4 — Leads, medición y mini-CRM
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**
Lee primero `00-CONTRADICCIONES-Y-SUPUESTOS.md`, en especial C3 (definición de lead) y R4.

---

## Objetivo

Producir la evidencia que sostiene la renovación de la mensualidad (R3): un reporte mensual que muestre cuánta gente vio el inventario, cuánta intentó contactar y cuántos contactos con datos llegaron, atribuidos al vehículo que los originó.

**Criterio de éxito de la épica:** al final del mes 1, el reporte responde sin ambigüedad "¿qué me dio esta plataforma?" con números que el cliente puede contrastar con su propio WhatsApp.

## Alcance

**Dentro:** eventos de tracking, botones de contacto instrumentados, formularios, mini-CRM (estado y notas), dashboard, reporte del mes, anti-spam.
**Fuera:** pipeline de ventas completo (D11), integración con WhatsApp Business API (D5, exploración futura), atribución de cierre a venta, cuentas de comprador.

---

## Historias

### EP4-01 · Registrar vistas de ficha · `MVP-crítico`
**Como** admin **quiero** saber cuántas veces se vio cada unidad **para** identificar qué inventario atrae y cuál no (D12).

Criterios de aceptación:
- Se registra `page_view` con `tenant_id`, `vehicle_id`, fecha y origen (referrer).
- Deduplicación: una vista por vehículo por sesión en ventana de 30 minutos (R4).
- El registro es asíncrono y no bloquea el renderizado ni afecta el LCP (EP3-15).
- Funciona con `sessionStorage`, sin cookies persistentes ni identificadores de terceros (S11).
- Se descartan visitas con user-agent de rastreador conocido — si no, el dashboard reporta a Googlebot como cliente potencial.

Dependencias: EP3-03.

---

### EP4-02 · Contacto por WhatsApp con mensaje precargado · `MVP-crítico`
**Como** comprador **quiero** escribir por WhatsApp con la unidad ya identificada **para** no tener que explicar cuál me interesa.

Criterios de aceptación:
- Enlace `wa.me` al número del tenant (`site_settings`, D13) con texto precargado que incluye marca, modelo, año y URL de la ficha.
- Se registra `whatsapp_click` **antes** de abrir el enlace, sin retrasar la apertura de forma perceptible.
- El número por vehículo existe en BD pero no se usa ni se muestra en MVP (D13).
- En escritorio abre WhatsApp Web; en móvil, la app.
- Si la unidad está apartada, el texto precargado lo menciona.

Dependencias: EP1-06, EP3-03.

---

### EP4-03 · Contacto telefónico instrumentado · `MVP`
**Como** admin **quiero** saber cuántos tocaron el botón de teléfono **para** medir el canal completo.

Criterios de aceptación:
- Enlace `tel:` que registra `phone_click` con vehículo cuando aplica.
- En escritorio, donde `tel:` sirve de poco, el botón muestra el número en pantalla y el clic sigue contando.

Dependencias: EP1-06.

---

### EP4-04 · Formulario de contacto · `MVP-crítico`
**Como** comprador **quiero** dejar mis datos sin usar WhatsApp **para** que me busquen cuando yo no puedo hablar.

Criterios de aceptación:
- Campos: nombre, teléfono, correo, mensaje, y vehículo de interés precargado si viene de una ficha.
- Checkbox de consentimiento obligatorio con enlace al aviso de privacidad (S6). Sin marcar, no se envía.
- Validación en el cliente y en el servidor; mensajes de error específicos por campo.
- Al enviar: se crea un registro en `leads` con estado `nuevo` y un `lead_events` de tipo `form_submit`.
- Confirmación visible en pantalla con el tiempo de respuesta esperado.
- Honeypot y límite de envíos por IP (R4).

Dependencias: EP3-03, EP3-12, EP1-10.

---

### EP4-05 · Formulario de solicitud de blindaje · `MVP`
**Como** interesado en blindar mi auto **quiero** pedir información **para** recibir una propuesta (S3).

Criterios de aceptación:
- Campos de S3: nombre, teléfono/WhatsApp, correo, vehículo a blindar (marca, modelo, año), nivel deseado, comentarios, más consentimiento.
- Genera un lead con origen `servicio` y un evento `service_request`, distinguible de los leads de inventario en la tabla y en el dashboard.
- Los campos adicionales del servicio se guardan estructurados, no concatenados dentro del mensaje.
- Pendiente de S3: confirmar con AFYSA si se agregan presupuesto estimado y plazo.

Dependencias: EP3-11, EP1-08.

---

### EP4-06 · Tabla de leads · `MVP-crítico`
**Como** admin **quiero** ver todos los leads en una sola pantalla **para** no perder ninguno (D11).

Criterios de aceptación:
- Columnas: fecha, nombre, teléfono, correo, origen (inventario / servicio / contacto general), vehículo, estado.
- Filtros por estado, origen, rango de fechas y vehículo. Buscador por nombre, teléfono y correo.
- Los leads nuevos se distinguen visualmente sin necesidad de filtrar.
- Ordenado por fecha descendente por default.
- Contador de leads del mes en curso arriba de la tabla.

Dependencias: EP4-04, EP4-05.

---

### EP4-07 · Estado y notas del lead · `MVP-crítico`
**Como** admin **quiero** marcar en qué va cada lead y anotar qué pasó **para** dar seguimiento sin una hoja de cálculo aparte (D11).

Criterios de aceptación:
- Estados: `nuevo`, `contactado`, `cerrado`. Sin pipeline adicional (D11).
- Notas acumulativas con fecha y autor; no se sobrescriben.
- Cambiar estado desde la tabla sin abrir el detalle.
- El detalle muestra el vehículo de interés con enlace a su ficha y todos los eventos asociados a esa sesión si se pueden correlacionar.

Dependencias: EP4-06.

---

### EP4-08 · Aviso de lead nuevo · `MVP`
**Como** admin **quiero** enterarme de inmediato de un lead nuevo **para** responder antes que la competencia.

Criterios de aceptación:
- Correo a las direcciones configuradas del tenant, con nombre, teléfono, vehículo y enlace directo al lead.
- Configurable: activado/desactivado y lista de destinatarios.
- No se envía por WhatsApp (requiere WhatsApp Business API, fuera de alcance en MVP — D5).
- Si el envío falla, el lead nunca se pierde: el registro en BD es la fuente de verdad.

Dependencias: EP4-04.

---

### EP4-09 · Dashboard · `MVP-crítico`
**Como** admin **quiero** un tablero con lo esencial **para** saber si esto sirve sin pedir un reporte (§9).

Criterios de aceptación, con las tres métricas separadas según C3/S8:
- **Leads del mes**: registros con datos de contacto, comparado con el mes anterior.
- **Intenciones de contacto del mes**: `whatsapp_click` + `phone_click`, mostradas aparte y etiquetadas como tales.
- **Vistas del mes**: `page_view`.
- **Vehículos más vistos**: top 10 con vistas, intenciones y leads por unidad (D12).
- **Vehículos con más leads**: top 10.
- **Frescura del inventario**: porcentaje revisado en los últimos 7 días (KPI 2, EP2-12).
- **Tiempo promedio de publicación**: KPI 1 (EP2-02).
- Todo con selector de rango de fechas y estado vacío que explique qué falta para tener datos.

Dependencias: EP4-01 a EP4-05, EP2-12.

---

### EP4-10 · Reporte del mes 1 · `MVP`
**Como** operador **quiero** exportar el reporte mensual **para** sostener la conversación de renovación con evidencia (R3).

Criterios de aceptación:
- Exportación en PDF con el resumen y en CSV con el detalle de leads.
- Incluye baseline del primer mes y una nota explícita: el KPI 3 mide, no compromete meta (§10).
- El PDF lleva el logo del tenant y el periodo cubierto.

Dependencias: EP4-09.

---

### EP4-11 · Protección contra escritura anónima abusiva · `MVP-crítico`
**Como** operador **quiero** que nadie infle los números ni llene la tabla de basura **para** que el reporte sea creíble (R4).

Criterios de aceptación:
- Honeypot invisible en todos los formularios; envío descartado en silencio si se llena.
- Límite de envíos y de eventos por IP en la capa de borde, con umbral configurable.
- `event_type` validado contra lista cerrada en la base de datos, no solo en el cliente.
- Longitud máxima por campo aplicada en BD.
- Los anónimos pueden insertar en `lead_events` y `leads`, pero **no leer nada** de esas tablas.
- Deduplicación de `page_view` (EP4-01).

Dependencias: EP4-01, EP4-04.

---

### EP4-12 · Exportar y filtrar leads históricos · `post-piloto`
Búsqueda avanzada, etiquetas libres y exportación filtrada. En MVP basta con la tabla y el CSV del reporte.

---

### EP4-13 · Fee por lead calificado vía WhatsApp Business API · `post-piloto`
Explícitamente marcado como exploración futura en D5. Se anota para no reabrirlo durante el piloto.

---

## Dependencias hacia otras épicas

| Necesita de | Para |
|---|---|
| Épica 1 (`site_settings`, cuentas) | Número de WhatsApp, destinatarios de aviso |
| Épica 2 (`vehicles`, `reviewed_at`) | Atribución por vehículo, KPI 2 |
| Épica 3 (fichas, botones, formularios) | Disparo de todos los eventos |

Ninguna otra épica depende de esta: **es la última que puede construirse antes de AI**, pero la primera cuyo valor ve el cliente.

---

## Trazabilidad

| Historia | Origen en el Documento Maestro |
|---|---|
| EP4-01 | D12, §9 |
| EP4-02 | §9, D13, §5 |
| EP4-03 | §9 |
| EP4-04 | §9, D6, S6 |
| EP4-05 | §5, S3, §9 |
| EP4-06 | D11, §6 |
| EP4-07 | D11 |
| EP4-08 | §9 (implícito en valor de leads) |
| EP4-09 | §9, §10, D12 |
| EP4-10 | R3, §10 |
| EP4-11 | R4 (nuevo), §9 |
| EP4-12 | §11 |
| EP4-13 | D5 |

---

## Riesgo propio de la épica

La plataforma mide hasta el clic; la venta ocurre en WhatsApp, fuera de la plataforma. Eso significa que **el reporte nunca podrá probar ingresos atribuibles**, solo intención de contacto. Si la conversación de renovación se plantea como "te generamos X ventas", pierde: el cliente contrastará con su realidad y no cuadrará. Se gana planteándola como "X personas vieron tu inventario y Y te escribieron por él, aquí está cuál auto lo provocó" — que es información que el cliente **no tiene por ningún otro medio** y que Mercado Libre no le da desglosada por unidad. Vale la pena decidir esto antes de escribir la primera plantilla del reporte, no después.
