# E1 · Épica 2 — Inventario
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**
Lee primero `00-CONTRADICCIONES-Y-SUPUESTOS.md`.

---

## Objetivo

Que el encargado del lote capture y publique un vehículo en menos de 5 minutos sin contar fotos (KPI 1), y que el inventario histórico completo quede intacto y consultable, porque los vehículos nunca se borran (§7).

**Criterio de éxito de la épica:** una persona sin conocimientos técnicos publica su tercer vehículo sin volver a leer instrucciones.

## Alcance

**Dentro:** categorías, catálogo de marcas y modelos, alta y edición de vehículos, blindaje, precio, estados e historial, galería, destacados, banderas de confianza, VIN interno, revisión de frescura, duplicado.
**Fuera:** carga masiva CSV (V2, §7), procesamiento AI de fotos (Épica 5), publicación cruzada a Mercado Libre o Facebook (fase B).

---

## Historias

### EP2-01 · Gestionar categorías · `MVP-crítico`
**Como** admin **quiero** crear y ordenar las categorías de mi lote **para** que el catálogo se agrupe como yo vendo.

Criterios de aceptación:
- Crear, renombrar, reordenar (arrastrar) y ocultar categorías.
- Slug único por tenant; al renombrar, el slug **no** cambia salvo confirmación explícita (rompe URLs).
- No se puede eliminar una categoría con vehículos: solo ocultarse. Oculta = no aparece en el menú ni en el sitemap, pero sus fichas siguen vivas.
- Categorías precargadas para AFYSA: Autos Blindados, Camionetas Blindadas, Pick Up's Blindadas, Autos Clásicos, Vehículos sin Blindaje, Lanchas y Motos.
- El orden definido aquí es el orden del catálogo público y del menú.

Dependencias: EP1-01.

---

### EP2-02 · Alta de vehículo en pasos · `MVP-crítico`
**Como** admin **quiero** capturar un vehículo en pasos cortos **para** publicarlo en menos de 5 minutos.

Pasos: **1** Identificación y mecánica → **2** Blindaje → **3** Comercial → **4** Fotos y video → **5** Descripción y publicación.

Criterios de aceptación:
- Desde el primer campo válido el vehículo existe como `borrador`; se puede abandonar y retomar sin perder nada.
- Cada paso valida solo lo suyo; se puede avanzar con campos opcionales vacíos.
- Barra de progreso con los 5 pasos siempre visible y navegable hacia atrás.
- Mínimos para publicar: marca, modelo, año, kilometraje, categoría, precio **o** "a consultar", ≥1 foto, descripción. El botón Publicar está inhabilitado y dice qué falta.
- El paso 2 se salta automáticamente si el vehículo no es blindado.
- **Medición del KPI 1:** el sistema guarda el tiempo entre creación del borrador y publicación, excluyendo el tiempo de subida de fotos, y lo promedia en el dashboard. Sin esto, el KPI 1 se "mide" con un cronómetro y una anécdota.

Dependencias: EP2-01, EP2-03.

---

### EP2-03 · Catálogo normalizado de marcas y modelos · `MVP-crítico`
**Como** admin **quiero** elegir marca y modelo de una lista **para** que el filtro público no se llene de variantes escritas a mano (S13).

Criterios de aceptación:
- Campo con búsqueda tipo combobox; escribir filtra, no crea.
- Si la marca o el modelo no existe, un botón explícito "Agregar" lo crea y lo deja disponible para futuras capturas.
- Versión/trim sí es texto libre (es demasiado variable para normalizar).
- El filtro público solo lista marcas y modelos con al menos un vehículo publicado y visible.

Dependencias: EP1-01. **Bloquea D15.**

---

### EP2-04 · Atributos de blindaje · `MVP-crítico`
**Como** admin **quiero** registrar el blindaje con campos estructurados **para** que el filtro por nivel funcione y la ficha sea creíble.

Criterios de aceptación:
- `¿Blindado?` sí/no. En "no", el resto del paso se oculta y se guarda nulo.
- Nivel: lista cerrada (III, IIIA, IV, V, VR4, VR6, VR7, VR9 — lista final a confirmar con AFYSA).
- Blindadora: catálogo con opción de agregar.
- Origen: de planta / post-venta.
- Certificación o dictamen: sí/no + texto opcional con la institución.
- El nivel alimenta el filtro D15 y el JSON-LD de la ficha como propiedad adicional.

Dependencias: EP2-02.

---

### EP2-05 · Precio y visibilidad del precio · `MVP-crítico`
**Como** admin **quiero** decidir si el precio se muestra o se maneja "a consultar" **para** proteger márgenes en unidades sensibles.

Criterios de aceptación:
- Captura solo en MXN en la interfaz; la BD guarda `currency` con default `MXN` (§7).
- Formato con separador de miles automático al escribir.
- Toggle "Precio a consultar": oculta el precio en catálogo y ficha y lo sustituye por un llamado a contacto.
- Con precio oculto, el JSON-LD omite `price` pero conserva `availability` — así la ficha sigue siendo elegible como producto sin declarar un precio falso.
- El precio nunca aparece en la imagen de Open Graph (queda desactualizado en el caché de las redes).

Dependencias: EP2-02.

---

### EP2-06 · Estado, publicación e historial · `MVP-crítico`
**Como** admin **quiero** cambiar el estado de una unidad y ver su historia **para** saber qué pasó con cada auto sin borrar nada (§7, D14).

Criterios de aceptación:
- Estados: `disponible`, `apartado`, `vendido` (C1/S7). `Consignación` es una bandera interna aparte, no un estado.
- `disponible` y `apartado` son públicos; `apartado` muestra etiqueta. `vendido` desaparece del sitio y su URL responde 301 hacia su categoría (D14).
- Toda transición escribe en `vehicle_status_history`: estado anterior, nuevo, usuario, fecha y nota opcional.
- El historial es visible en la ficha del admin como línea de tiempo.
- **No existe acción de eliminar** en ninguna pantalla. Confirmación explícita al marcar vendido, porque es irreversible desde el punto de vista de SEO.

Dependencias: EP2-02.

---

### EP2-07 · Galería ordenable · `MVP-crítico`
**Como** admin **quiero** subir y ordenar fotos **para** que la primera sea la que vende.

Criterios de aceptación:
- Subida múltiple con arrastrar y soltar; progreso por archivo.
- Reordenar arrastrando; la posición 1 es la portada en catálogo, ficha y Open Graph.
- Formatos JPG, PNG, WEBP, HEIC. Límite por archivo y por vehículo, con mensaje claro al excederlo.
- Conversión automática a WEBP con variantes responsivas para el sitio público; **el archivo original se conserva siempre** (§8).
- Eliminar una foto pide confirmación y no borra el original de inmediato (papelera de 30 días).
- Texto alternativo generado por defecto como "marca modelo año — foto N" y editable (SEO de imágenes).

Dependencias: EP2-02.

---

### EP2-08 · Vehículos destacados · `MVP`
**Como** admin **quiero** marcar unidades como destacadas **para** controlar qué aparece en la home.

Criterios de aceptación:
- Toggle en la ficha y acción rápida desde la lista.
- Máximo configurable (default 6); al superarlo el sistema avisa cuál sacar.
- Marcar `vendido` retira el destacado automáticamente.

Dependencias: EP2-06.

---

### EP2-09 · Banderas de confianza y VIN interno · `MVP`
**Como** comprador anónimo **quiero** ver señales verificables de que la unidad está en regla **para** confiar en un lote que no conozco (D16).

Criterios de aceptación:
- Tres banderas independientes: certificado, libre de gravamen, dictamen disponible. Se muestran como sellos en la ficha **solo si están activas** (un sello en gris "no disponible" hace daño).
- VIN: campo opcional, solo admin.
- **El VIN no debe aparecer nunca** en HTML público, JSON-LD, atributos de datos, nombres de archivo de imagen, sitemap ni respuestas de API anónimas. Criterio verificable: buscar el VIN en el código fuente de la ficha pública no devuelve resultados.

Dependencias: EP2-02.

---

### EP2-10 · Inventario histórico completo · `MVP`
**Como** admin **quiero** consultar todo el inventario, incluido lo vendido **para** tener la memoria comercial del lote (§6, §7).

Criterios de aceptación:
- Lista con filtros por estado (incluido vendido), categoría, marca, blindado, consignación y rango de fechas.
- Buscador libre por marca, modelo, año y VIN.
- Columnas: portada, marca/modelo/año, precio, estado, vistas, leads, última revisión.
- Ordenable por fecha de alta, precio y vistas.
- Paginación o scroll infinito con conteo total visible.

Dependencias: EP2-06, Épica 4 (para las columnas de vistas y leads).

---

### EP2-11 · Duplicar vehículo · `MVP`
**Como** admin **quiero** duplicar una unidad **para** capturar más rápido cuando llegan dos autos casi iguales (apoya KPI 1).

Criterios de aceptación:
- Copia todos los campos técnicos, comerciales y de contenido.
- **No** copia: VIN, fotos, video, estado (nace `borrador`), historial, destacado.
- El duplicado abre directamente en el paso 1 para corregir.

Dependencias: EP2-02.

---

### EP2-12 · Marcar como revisado y control de frescura · `MVP`
**Como** admin **quiero** confirmar que una unidad sigue vigente **para** que el inventario publicado sea confiable (KPI 2, C2).

Criterios de aceptación:
- Botón "Marcar revisado" en la ficha y acción masiva desde la lista (seleccionar varias).
- Se guarda `reviewed_at` y el usuario que revisó.
- Toda unidad publicada con más de 7 días sin revisión muestra un indicador ámbar en el admin; más de 21 días, rojo.
- El dashboard muestra el porcentaje de unidades publicadas revisadas en los últimos 7 días — ese número **es** el KPI 2.
- Publicar o cambiar de estado cuenta como revisión; editar un campo cualquiera **no** cuenta (evita inflar el indicador con cambios triviales).

Dependencias: EP2-06.

---

### EP2-13 · Video del vehículo · `MVP`
**Como** admin **quiero** asociar un video a la unidad **para** mostrarla en movimiento.

Criterios de aceptación:
- Se acepta video generado por la plataforma (Épica 5) o un enlace externo (YouTube).
- Un video principal por vehículo; se muestra dentro de la galería como primer elemento reproducible.
- El video no bloquea el LCP de la ficha: se carga con póster estático.

Dependencias: EP2-07. Generación en Épica 5.

---

### EP2-14 · Bandera de consignación · `MVP`
**Como** admin **quiero** distinguir las unidades en consignación **para** saber cuáles no son propias sin afectar su visibilidad pública (C1/S7).

Criterios de aceptación:
- Casilla interna en el paso comercial. Nunca visible en público.
- Filtrable en el inventario del admin.
- No altera el estado ni la publicación.

Dependencias: EP2-06.

---

### EP2-15 · Carga masiva desde CSV · `post-piloto`
Importación del histórico del lote con mapeo de columnas y previsualización de errores. Explícitamente V2 según §7. En el piloto, la carga inicial es manual (E5, S2).

---

## Dependencias hacia otras épicas

| Esta épica entrega | Lo necesita |
|---|---|
| `vehicles`, `categories`, `brands`, `models` | Épica 3 (todo el sitio público) |
| Galería y originales | Épica 5 (procesamiento AI) |
| Estados y publicación | Épica 3 (redirects, etiqueta apartado, sitemap) |
| `reviewed_at` | Épica 4 (dashboard, KPI 2) |
| `vehicle_id` | Épica 4 (eventos y leads por vehículo) |

---

## Trazabilidad

| Historia | Origen en el Documento Maestro |
|---|---|
| EP2-01 | §5 (taxonomía), §6, §7 |
| EP2-02 | §7 (flujo de alta), KPI 1 |
| EP2-03 | §7 (identificación), D15 |
| EP2-04 | §7 (blindaje), D15 |
| EP2-05 | §7 (comercial), D8 |
| EP2-06 | §7, D14 |
| EP2-07 | §7 (contenido), §8 |
| EP2-08 | §5 (home), §7 |
| EP2-09 | D16, §5 |
| EP2-10 | §6, §7 |
| EP2-11 | KPI 1 |
| EP2-12 | KPI 2, C2 |
| EP2-13 | §7, D7 |
| EP2-14 | §7 (consignación), C1 |
| EP2-15 | §7 (V2) |

---

## Riesgo propio de la épica

El objetivo de "< 5 minutos" y la ambición de campos del §7 tiran en direcciones opuestas: el §7 define más de 30 campos. La única forma de cumplir ambos es que **la mayoría de los campos sean opcionales y estén colapsados por default**, y que los 8 obligatorios estén en los dos primeros pasos. Si en la práctica el cliente llena todo, el tiempo real será de 10 a 12 minutos y el KPI 1 fallará por diseño, no por implementación. Conviene decidir ahora si el KPI 1 mide "captura mínima publicable" (recomendado) o "captura completa".
