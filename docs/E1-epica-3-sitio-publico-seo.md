# E1 · Épica 3 — Sitio público y SEO
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**
Lee primero `00-CONTRADICCIONES-Y-SUPUESTOS.md`.

---

## Objetivo

Que cada ficha de vehículo sea una página indexable por sí misma, que Google la encuentre sin ayuda y que el 100% de las fichas esté indexado en dos semanas (KPI 4). El SEO es constraint rector (D8): si una decisión de UI lo compromete, gana el SEO.

**Criterio de éxito de la épica:** buscar en Google el modelo exacto de una unidad publicada más el nombre del lote la devuelve en la primera página, dos semanas después de publicarla.

## Alcance

**Dentro:** home, catálogo, ficha, servicio especial, nosotros, contacto, aviso de privacidad, 404, filtros D15, metadatos, JSON-LD, sitemap, redirects, pre-rendering, rendimiento móvil.
**Fuera:** blog o contenido editorial, multi-idioma, marketplace (D1), cuentas de comprador.

---

## Historias

### EP3-01 · Home · `MVP-crítico`
**Como** comprador anónimo **quiero** entender en 5 segundos qué vende este lote **para** decidir si sigo navegando.

Criterios de aceptación:
- Bloques: hero (título, subtítulo, imagen, llamado a acción), categorías destacadas, vehículos destacados (EP2-08), propuesta de valor, servicio especial si está activo, contacto.
- Todo el texto del hero y la propuesta de valor es editable desde el admin (contenido, no diseño — D9).
- Si no hay vehículos destacados, el bloque muestra los últimos publicados en lugar de quedar vacío.
- Title y meta description propios y editables.

Dependencias: EP1-06, EP2-08.

---

### EP3-02 · Catálogo con filtros · `MVP-crítico`
**Como** comprador **quiero** filtrar por marca/modelo y nivel de blindaje **para** llegar rápido a lo que me interesa (D15).

Criterios de aceptación:
- Listado agrupado por categorías, en el orden definido en EP2-01.
- Filtros: marca → modelo (dependiente) y nivel de blindaje. **Sin filtro de precio ni de año** (D15).
- Combinables; contador de resultados siempre visible.
- Sin resultados: mensaje con acción para limpiar filtros y enlace a la categoría completa.
- Los filtros se reflejan en la URL como parámetros de consulta, y toda URL con filtros lleva `canonical` hacia la categoría sin filtros, para no generar contenido duplicado.
- En móvil los filtros se abren en panel inferior; el botón muestra cuántos filtros hay activos.
- Cada tarjeta muestra: portada, marca modelo año, kilometraje, nivel de blindaje si aplica, precio o "a consultar", etiqueta Apartado si aplica.

Dependencias: EP2-01, EP2-03, EP2-04.

---

### EP3-03 · Ficha de vehículo · `MVP-crítico`
**Como** comprador **quiero** toda la información de la unidad en una página **para** decidir si contacto al lote.

Criterios de aceptación:
- Galería con navegación por gestos en móvil y visor ampliado; video primero si existe.
- Ficha técnica agrupada: identificación, mecánica, blindaje. Campos vacíos **no** se muestran (una fila "Tracción: —" resta credibilidad).
- Sellos de confianza activos (D16); VIN nunca visible (EP2-09).
- Precio o "a consultar" (EP2-05); etiqueta Apartado si aplica (D14).
- Botones de contacto: WhatsApp, teléfono, formulario — todos con tracking (Épica 4).
- Bloque "unidades similares" de la misma categoría (mejora indexación por enlaces internos).
- El botón de WhatsApp permanece accesible al hacer scroll en móvil.

Dependencias: EP2-02 a EP2-09.

---

### EP3-04 · URL limpia y estable por vehículo · `MVP-crítico`
**Como** operador **quiero** URLs propias, legibles y permanentes por unidad **para** que el posicionamiento acumulado no se pierda (D8, S12, S14).

Criterios de aceptación:
- Formato: `/vehiculos/{marca}-{modelo}-{año}-{nivel-si-aplica}-{id-corto}`. Plano, no anidado bajo categoría (S12).
- El slug se genera al crear y **no cambia** al editar campos.
- Si se fuerza un cambio de slug, el anterior se conserva y responde 301 hacia el nuevo.
- Sin mayúsculas, sin acentos, sin caracteres especiales, sin barra final.
- Categorías: `/{slug-categoria}`. Servicio especial: `/{slug-servicio}` (URL propia y dedicada, §5).

Dependencias: EP2-02.

---

### EP3-05 · Metadatos dinámicos y Open Graph · `MVP-crítico`
**Como** operador **quiero** que cada página tenga metadatos propios **para** que se indexe y se comparta bien (D8).

Criterios de aceptación:
- `title`, `meta description` y `canonical` únicos y generados por plantilla en cada tipo de página, con posibilidad de sobrescribir manualmente en la ficha.
- Open Graph y Twitter Card con imagen: portada del vehículo en categorías y fichas, logo del lote como respaldo.
- La imagen de Open Graph respeta 1200×630 y no lleva precio sobreimpreso (EP2-05).
- Longitudes controladas: title ≤ 60 caracteres, description ≤ 155.
- Verificable: compartir una ficha en WhatsApp muestra portada, título y descripción correctos.

Dependencias: EP3-04.

---

### EP3-06 · Datos estructurados schema.org/Vehicle · `MVP-crítico`
**Como** operador **quiero** JSON-LD válido por unidad **para** ser elegible en resultados enriquecidos (D8).

Criterios de aceptación:
- `Vehicle` con `brand`, `model`, `vehicleModelDate`, `mileageFromOdometer`, `color`, `vehicleTransmission`, `fuelType`, más `additionalProperty` para nivel de blindaje y blindadora.
- `offers` con `price`, `priceCurrency: MXN` y `availability` (`InStock` para disponible, `PreOrder` o equivalente para apartado). Con precio oculto se omite `price` y se conserva `availability`.
- `AutoDealer` en home y contacto con dirección, teléfono y horarios desde `site_settings`.
- `BreadcrumbList` en categorías y fichas.
- Criterio verificable: la prueba de resultados enriquecidos de Google devuelve cero errores en una ficha con precio y en una sin precio.

Dependencias: EP3-03, EP1-06.

---

### EP3-07 · Sitemap y robots · `MVP-crítico`
**Como** operador **quiero** un sitemap automático **para** que Google descubra las fichas nuevas sin esperar (D8).

Criterios de aceptación:
- `sitemap.xml` generado desde la BD, no a mano.
- Incluye: home, categorías visibles, fichas publicadas visibles, servicio especial activo, nosotros, contacto, aviso de privacidad.
- Excluye: vendidos, borradores, categorías ocultas, ruta de login.
- `lastmod` refleja la última modificación real de cada página.
- Se regenera al publicar, despublicar o cambiar estado.
- `robots.txt` permite el rastreo general, declara el sitemap y **no menciona la ruta de login** (C4).

Dependencias: EP2-06, EP3-04.

---

### EP3-08 · Retiro de vendidos con redirección · `MVP-crítico`
**Como** operador **quiero** que las URLs de unidades vendidas redirijan a su categoría **para** conservar el valor de los enlaces en vez de acumular errores 404 (D14).

Criterios de aceptación:
- Marcar vendido → la URL responde **301** hacia la categoría principal de esa unidad.
- La ficha sale del sitemap y del catálogo en la misma operación.
- Si la categoría está oculta o fue retirada, la redirección va al catálogo general.
- La caché de pre-rendering se invalida al instante.

Dependencias: EP2-06, EP3-07, EP1-09.

---

### EP3-09 · Etiqueta Apartado · `MVP-crítico`
**Como** comprador **quiero** ver qué unidades están apartadas **para** no perder tiempo, y **como** lote **quiero** que se vean **para** demostrar movimiento (D14).

Criterios de aceptación:
- Etiqueta visible en la tarjeta del catálogo y en la ficha.
- La unidad sigue indexada y contactable (un apartado puede caerse).
- Los botones de contacto siguen activos y el mensaje precargado de WhatsApp lo menciona.

Dependencias: EP2-06.

---

### EP3-10 · Capa de pre-rendering · `MVP-crítico`
**Como** operador **quiero** entregar HTML ya renderizado a los rastreadores **para** neutralizar la limitación de indexabilidad de Lovable (R1).

Criterios de aceptación:
- Detección por user-agent de rastreadores (Googlebot, Bingbot, bots de redes sociales para las vistas previas de enlaces).
- La respuesta al rastreador contiene el contenido completo, metadatos y JSON-LD en el HTML inicial.
- El contenido entregado al rastreador es idéntico al que ve el usuario (nada de cloaking, que es penalizable).
- Caché con invalidación por publicación y expiración máxima de 24 horas.
- Si la capa cae, el sitio sigue funcionando para usuarios; se registra una alerta.
- Verificación documentada con comando reproducible (`curl` con user-agent de Googlebot).

Dependencias: EP1-09. **Es el mayor riesgo técnico del proyecto (R1).**

---

### EP3-11 · Página de servicio especial: Solicitud de blindaje · `MVP`
**Como** AFYSA **quiero** una página propia para mi servicio de blindaje **para** que rankee por sí misma y no dependa del catálogo (§5).

Criterios de aceptación:
- URL dedicada, no un ancla dentro de la home.
- Contenido editable: encabezado, descripción, niveles de blindaje ofrecidos, proceso, preguntas frecuentes, galería.
- Formulario con los campos de S3: nombre, teléfono/WhatsApp, correo, vehículo a blindar (marca/modelo/año), nivel deseado, comentarios, más checkbox de consentimiento.
- Metadatos, JSON-LD de `Service` y entrada en el sitemap propios.
- Enlazada desde el menú principal solo si el módulo está activo (EP1-08).

Dependencias: EP1-08, Épica 4 (envío del formulario).

---

### EP3-12 · Nosotros y Contacto · `MVP`
**Como** comprador **quiero** saber quién es este lote y cómo llegar **para** confiar antes de escribir.

Criterios de aceptación:
- Nosotros: texto e imágenes editables, sin plantilla rígida de bloques.
- Contacto: mapa, dirección, teléfonos, WhatsApp, horarios y formulario, todo desde `site_settings`.
- El mapa carga de forma diferida (no debe penalizar el rendimiento).
- Los horarios se muestran también como JSON-LD `openingHours`.

Dependencias: EP1-06.

---

### EP3-13 · Aviso de privacidad público · `MVP`
Página con la plantilla del tenant (EP1-10), enlazada desde el footer y desde todos los formularios, indexable, con fecha de actualización.

Dependencias: EP1-10.

---

### EP3-14 · Errores y estados vacíos · `MVP`
**Como** comprador **quiero** que un enlace roto no me expulse del sitio **para** seguir viendo inventario.

Criterios de aceptación:
- 404 con buscador, categorías y últimos vehículos publicados.
- Categoría sin unidades: mensaje y enlace a otras categorías, no una página en blanco.
- Todos los estados vacíos ofrecen una acción; ninguno es un callejón sin salida.

---

### EP3-15 · Rendimiento móvil · `MVP`
**Como** comprador en móvil con datos móviles **quiero** que la ficha cargue rápido **para** no abandonar.

Criterios de aceptación:
- LCP < 2.5 s en 4G simulada sobre la ficha de vehículo.
- Imágenes en WEBP con `srcset` responsivo; carga diferida en todo menos la portada.
- CLS < 0.1: las imágenes reservan su espacio antes de cargar.
- Fuentes con `font-display: swap`.
- Objetivo Lighthouse móvil ≥ 85 en rendimiento y 100 en SEO.

Dependencias: EP2-07.

---

### EP3-16 · Verificación de indexación · `MVP-crítico`
**Como** operador **quiero** confirmar que Google indexó las fichas **para** validar el KPI 4 y, con él, R1.

Criterios de aceptación:
- Propiedad dada de alta en Google Search Console con el dominio verificado.
- Sitemap enviado y aceptado.
- A las 2 semanas del lanzamiento se registra: fichas publicadas vs. fichas indexadas, con captura de la cobertura.
- Si la cobertura es menor al 100%, se documenta la causa reportada por Search Console antes de tocar nada (R1 dice: se ajusta la capa, no la herramienta).

Dependencias: EP3-07, EP3-10. **Este es el KPI 4.**

---

### EP3-17 · Multi-idioma · `fuera de alcance`
No hay caso de uso en el piloto. Anotado para que no se reabra.

---

## Dependencias hacia otras épicas

| Esta épica entrega | Lo necesita |
|---|---|
| Fichas y catálogo renderizados | Épica 4 (los eventos se disparan aquí) |
| Botones de contacto | Épica 4 (`whatsapp_click`, `phone_click`) |
| Formularios de contacto y blindaje | Épica 4 (`form_submit`, `service_request`) |
| Galería pública | Épica 5 (muestra las fotos procesadas) |

---

## Trazabilidad

| Historia | Origen en el Documento Maestro |
|---|---|
| EP3-01 | §5 (Home) |
| EP3-02 | §5 (Catálogo), D15 |
| EP3-03 | §5 (Ficha), D16 |
| EP3-04 | D8, §5, S12/S14 |
| EP3-05 | D8, §5 |
| EP3-06 | D8, §5 |
| EP3-07 | D8, §5 |
| EP3-08 | D14, §5 |
| EP3-09 | D14, §5 |
| EP3-10 | R1, §5, D3 |
| EP3-11 | §5 (Servicios especiales), S3 |
| EP3-12 | §5 |
| EP3-13 | S6 |
| EP3-14 | §5 (implícito) |
| EP3-15 | D8 (SEO como constraint) |
| EP3-16 | KPI 4, R1 |

---

## Riesgo propio de la épica

R1 no es un riesgo de implementación, es un riesgo de **veredicto**: el KPI 4 se mide dos semanas después del lanzamiento, cuando ya no hay margen para cambiar de arquitectura. Recomendación: no esperar al lanzamiento. En cuanto existan 3 fichas reales, poner el sitio en un subdominio temporal con `noindex` retirado únicamente para esas 3 URLs, enviarlas a Search Console y medir. Si el pre-rendering falla, se descubre semanas antes y con 3 URLs en juego, no con 80.
