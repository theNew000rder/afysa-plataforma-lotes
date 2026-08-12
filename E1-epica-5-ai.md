# E1 · Épica 5 — Pipeline AI (fotos y video)
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**
Lee primero `00-CONTRADICCIONES-Y-SUPUESTOS.md`, en especial S9.

---

## Objetivo

Que fotos tomadas con celular en un estacionamiento se vean como fotos de catálogo, sin que la unidad publicada deje de ser idéntica a la unidad física. La regla dura del §8 no es una preferencia estética: una discrepancia entre foto y vehículo en un auto blindado de varios millones de pesos es un problema legal, no un problema de calidad.

**Criterio de éxito de la épica:** en 20 fotos procesadas, cero alteraciones del vehículo detectadas en revisión humana.

## Alcance

**Dentro:** mejora de fotos, fondo estándar, difuminado de placas, conservación de originales, revisión humana, slideshow, contador y débito de créditos, manejo de fallas del proveedor.
**Fuera:** clip generativo real (on-demand, D7), edición manual de imágenes, generación de descripciones por AI (no está en el documento maestro; si se quiere, es decisión nueva).

**Orden:** esta épica va **al final del MVP** (§13). Requiere fotos reales de AFYSA para probarse; construirla antes es construir a ciegas.

---

## Historias

### EP5-01 · Mejora automática de foto · `MVP`
**Como** admin **quiero** mejorar iluminación y nitidez con un clic **para** que fotos de celular se vean profesionales (§8).

Criterios de aceptación:
- Acción disponible por foto y sobre la galería completa.
- Ajusta iluminación, contraste, balance de blancos y nitidez.
- **No** modifica color de carrocería ni interiores, no elimina rayones, golpes ni imperfecciones, no agrega ni quita partes.
- La foto original permanece intacta (EP5-04).
- Resultado en estado `pendiente_revision` (EP5-05).

Dependencias: EP2-07.

---

### EP5-02 · Fondo estándar del lote · `MVP`
**Como** admin **quiero** reemplazar el fondo por uno consistente **para** que el catálogo se vea uniforme (§8).

Criterios de aceptación:
- Patrón: extracción del vehículo, relight y fondo de estudio virtual (§8).
- Fondo configurable por tenant desde una biblioteca cerrada; se define al clonar (D9), el admin lo elige, no lo diseña.
- El recorte no debe comer espejos, antenas ni molduras. Un recorte defectuoso es motivo de rechazo automático en revisión.
- Se aplica a exteriores; en interiores está deshabilitado (no tiene sentido y el recorte falla).

Dependencias: EP5-01.

---

### EP5-03 · Difuminado de placas · `MVP-crítico`
**Como** operador **quiero** que las placas se oculten automáticamente **para** no publicar datos identificables de terceros (§8).

Criterios de aceptación:
- Detección y difuminado automático de placas delanteras y traseras.
- Si la detección no está segura, se marca la foto para revisión en lugar de publicarla sin difuminar.
- Verificación manual obligatoria antes de publicar cualquier foto exterior.
- Es la única operación AI que se aplica por default a toda foto exterior subida.

Dependencias: EP2-07.

---

### EP5-04 · Originales siempre conservados y reversibles · `MVP-crítico`
**Como** admin **quiero** poder volver a la foto original **para** no perder el material real si el procesamiento sale mal (§8).

Criterios de aceptación:
- Cada registro de medio guarda ruta del original y ruta de la versión procesada, por separado.
- El procesamiento **nunca sobrescribe** el original.
- Botón "Volver al original" en cada foto, sin costo de créditos.
- La versión que se publica es siempre una elección explícita: original o procesada.

Dependencias: EP2-07.

---

### EP5-05 · Revisión humana obligatoria · `MVP-crítico`
**Como** admin **quiero** aprobar cada resultado antes de publicarlo **para** garantizar que la AI no alteró el vehículo (D7, §8).

Criterios de aceptación:
- Toda salida de AI nace en `pendiente_revision`; nada llega al sitio público sin aprobación.
- Comparador lado a lado, original contra procesada, con zoom sincronizado.
- Acciones: aprobar, rechazar por alteración del vehículo, rechazar por calidad.
- Rechazar por alteración **repone el crédito** (S9, extensión de D7 de video a foto). Rechazar por calidad no lo repone.
- El motivo del rechazo queda registrado. Un proveedor con tasa de alteración alta se sustituye — ese registro es la evidencia.

Dependencias: EP5-01, EP5-02, EP5-08.

---

### EP5-06 · Video slideshow · `MVP`
**Como** admin **quiero** generar un video de la unidad con un clic **para** compartirlo en redes y WhatsApp (D7, §8).

Criterios de aceptación:
- Entrada: fotos aprobadas del vehículo, en el orden de la galería, editable antes de generar.
- Efecto Ken Burns, música de biblioteca libre de regalías (selección cerrada, licencia documentada), logo del lote como marca de agua (EP1-07).
- Cierre con datos de contacto y URL de la ficha.
- Salidas 16:9 para el sitio y 9:16 para redes (S15); duración 20–30 s.
- Descargable y asociable al vehículo (EP2-13).
- Regenerar cuesta créditos otra vez; el sistema lo advierte antes.

Dependencias: EP5-05, EP1-07, EP2-13.

---

### EP5-07 · Clip generativo de 3–5 s · `post-piloto / on-demand`
**Como** admin **quiero** un clip generativo corto como extra **para** destacar una unidad premium (D7).

Criterios de aceptación:
- Solo bajo pedido, cobrado en créditos, nunca automático.
- Revisión humana obligatoria; si altera el vehículo se descarta y **se repone el crédito** (D7, textual).
- No se ofrece en el flujo de alta para no confundirlo con el slideshow estándar.

---

### EP5-08 · Costo visible y débito de créditos · `MVP-crítico`
**Como** admin **quiero** saber cuánto cuesta cada operación antes de ejecutarla **para** no quedarme sin créditos a media carga (D10).

Criterios de aceptación:
- El costo en créditos se muestra **antes** de confirmar, incluido el costo total en operaciones por lote.
- Saldo insuficiente: la operación se bloquea con mensaje claro y vía de contacto para recargar. No se ejecuta a medias.
- El débito es atómico con el registro en `ai_credit_usage`: tipo de operación, cantidad, vehículo, usuario, fecha.
- Las reposiciones por rechazo (EP5-05, EP5-07) se registran como movimiento con su motivo, no como un ajuste silencioso del saldo.

Dependencias: EP1-11.

---

### EP5-09 · Procesamiento por lote · `MVP`
**Como** admin **quiero** procesar toda la galería de una unidad de una vez **para** no repetir el mismo clic 15 veces.

Criterios de aceptación:
- Selección múltiple o "toda la galería".
- Progreso por foto; una falla individual no cancela el resto.
- Solo se cobran las fotos efectivamente procesadas.
- La revisión sigue siendo foto por foto (EP5-05): no existe "aprobar todo".

Dependencias: EP5-01, EP5-08.

---

### EP5-10 · Falla del proveedor · `MVP`
**Como** admin **quiero** poder publicar aunque la AI no funcione **para** que un proveedor caído no detenga mi operación.

Criterios de aceptación:
- Error del proveedor: no se cobra crédito, se muestra mensaje claro y se ofrece reintentar.
- El vehículo se puede publicar con fotos originales sin ninguna restricción.
- Timeout definido; el trabajo pendiente no queda colgado indefinidamente.
- Los errores se registran para poder reclamar al proveedor.

Dependencias: EP5-08.

---

### EP5-11 · Selección de proveedor de procesamiento · `pendiente E4`
El §8 deja el proveedor "a especificar en E4". Criterios de evaluación que E4 debe responder: costo por imagen, latencia, calidad del recorte en vehículos oscuros y con superficies reflejantes (el peor caso para un blindado), detección de placas mexicanas, API estable, términos que permitan uso comercial de las imágenes resultantes, y región de procesamiento de datos.

---

## Dependencias hacia otras épicas

| Necesita de | Para |
|---|---|
| Épica 1 (créditos, logo) | Débito, saldo, marca de agua |
| Épica 2 (galería, originales, campo de video) | Entrada y salida del pipeline |
| Épica 3 | Publicación de las versiones aprobadas |

---

## Trazabilidad

| Historia | Origen en el Documento Maestro |
|---|---|
| EP5-01 | §8 (mejora automática) |
| EP5-02 | §8 (fondo estándar, patrón de industria) |
| EP5-03 | §8 (difuminado de placas) |
| EP5-04 | §8 (originales conservadas) |
| EP5-05 | D7, §8 (regla dura), S9 |
| EP5-06 | D7, §8 (slideshow estándar) |
| EP5-07 | D7 (add-on on-demand) |
| EP5-08 | D10, D5 |
| EP5-09 | §8 (costos y flujo) |
| EP5-10 | §8 (proveedor externo) |
| EP5-11 | §8 ("proveedor a especificar en E4") |

---

## Riesgo propio de la épica

La revisión humana obligatoria (D7, §8) es correcta y es también el cuello de botella: si cada foto exige comparación lado a lado, procesar 15 fotos de un vehículo cuesta más tiempo del que ahorra el procesamiento. El KPI 1 (< 5 min) y la revisión foto por foto no caben en la misma sesión de captura.

Recomendación: **separar el momento de captura del momento de procesamiento**. Se publica el vehículo con fotos originales (rápido, cumple KPI 1), y el procesamiento AI más su revisión ocurren después, como una cola de trabajo aparte que sustituye las fotos sin despublicar la unidad. Esto también protege al negocio: el inventario nunca espera a la AI para estar en línea.
