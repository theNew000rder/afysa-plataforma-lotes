# Lovable 07 · Capa SEO: metadatos, JSON-LD, sitemap, redirects, etiquetas

**Herramienta:** Lovable (chat)
**Historias:** EP3-05 (metadatos dinámicos y Open Graph), EP3-06 (schema.org/Vehicle), EP3-07 (sitemap y robots — la parte de contenido; la generación automática end-to-end vive en `claude-code/04`), EP3-08 (retiro de vendidos con redirección — la parte de routing en Lovable), EP3-09 (etiqueta Apartado)
**Depende de:** `lovable/06` (páginas ya existen), `supabase/04` (columnas de vehicles).
**Bloquea:** `claude-code/04` (necesita que estas rutas y metadatos existan para poder generar el sitemap real y verificar los redirects).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-3-sitio-publico-seo.md (EP3-05 a EP3-09) y D8 del
Documento Maestro: "SEO como constraint rector — si una decisión de UI
lo compromete, gana el SEO". Este prompt agrega la capa de metadatos y
datos estructurados sobre las páginas que ya existen; no cambia su
diseño visual.
```

## Prompt

```
**Metadatos y Open Graph (EP3-05)**:
- `title`, `meta description` y `canonical` únicos por página,
  generados por plantilla (home, categoría, ficha, servicio), con
  posibilidad de sobrescribir manualmente en la ficha de vehículo.
- Open Graph y Twitter Card con imagen: portada del vehículo en
  categorías/fichas, logo del lote (site_settings.logo_light_url) como
  respaldo si no hay portada.
- La imagen de Open Graph respeta 1200×630 y NO lleva el precio
  sobreimpreso (EP2-05 — el precio queda desactualizado en el caché de
  redes si se sobreimprime).
- Longitudes: title ≤ 60 caracteres, description ≤ 155 — trúncalas con
  criterio (no a la mitad de una palabra) si el contenido editable las
  excede.
- Verifica compartiendo una URL de ficha en un validador de Open Graph
  (o simulando el fetch de WhatsApp/Facebook) y confirma portada,
  título y descripción correctos.

**Datos estructurados schema.org/Vehicle (EP3-06)**:
- `Vehicle` en cada ficha: brand, model, vehicleModelDate,
  mileageFromOdometer, color, vehicleTransmission, fuelType, más
  `additionalProperty` para nivel de blindaje y blindadora.
- `offers` con price, priceCurrency: MXN, availability (InStock para
  disponible, PreOrder o equivalente para apartado). Con precio oculto
  (price_on_request), OMITE `price` pero conserva `availability` — no
  declares un precio falso ni omitas la oferta completa.
- `AutoDealer` en home y contacto con dirección, teléfono y horarios
  desde site_settings.
- `BreadcrumbList` en categorías y fichas.
- Verifica con la herramienta de resultados enriquecidos de Google
  sobre una ficha CON precio y otra SIN precio — ambas deben devolver
  cero errores. Documenta el resultado de ambas pruebas.

**Sitemap y robots (EP3-07, contenido)**:
- Deja las rutas y sus metadatos (`lastmod` real por página) listos
  para que `claude-code/04` construya `sitemap.xml` a partir de ellos.
  No implementes tú el cron de regeneración ni el servidor que sirve el
  archivo si eso corresponde a la capa de pre-rendering — coordina con
  ese prompt en vez de duplicar el mecanismo.
- La ruta de login (de `lovable/01`) debe quedar excluida de cualquier
  listado de rutas públicas que uses como fuente para el sitemap.

**Retiro de vendidos (EP3-08, routing)**:
- Al cargar la ruta de un vehículo con `status = 'vendido'`, responde
  con una redirección 301 hacia su categoría principal (o al catálogo
  general si la categoría está oculta o fue retirada) — configúralo a
  nivel de ruta/servidor, no como un `useEffect` que redirige después
  de montar el componente (eso es un 200 con JavaScript, no un 301 real
  ante rastreadores).

**Etiqueta Apartado (EP3-09)**:
- Visible en la tarjeta del catálogo (sobre la foto) y en la ficha
  (junto al `h1`).
- La unidad sigue indexada y contactable — los botones de contacto
  siguen activos y el mensaje precargado de WhatsApp (lovable/09) debe
  mencionar que está apartada.
```

## Qué NO hacer

- No implementes el redirect de "vendido" como una redirección del lado del cliente (`router.push` tras el montaje) — un rastreador que no ejecuta JavaScript vería un 200 con contenido vacío en vez de un 301, y eso es justo lo que EP3-08 y R1 buscan evitar.
- No sobreimprimas el precio en la imagen de Open Graph aunque parezca útil para compartir en WhatsApp — EP2-05 lo prohíbe explícitamente porque el precio queda obsoleto en el caché de la red social.
- No omitas la oferta completa (`offers`) cuando el precio está oculto — conserva `availability` sin `price`; omitir todo el bloque saca a la ficha de ser elegible como producto en resultados enriquecidos.

## Criterio de terminado

- Compartir una ficha en un validador de Open Graph muestra portada, título y descripción correctos, sin precio sobreimpreso.
- La prueba de resultados enriquecidos de Google pasa sin errores tanto en una ficha con precio como en una sin precio.
- Cargar la URL de un vehículo marcado como vendido responde con 301 real (verificable con `curl -I`, no solo observando el comportamiento en el navegador).
- La etiqueta Apartado aparece en tarjeta y ficha, y la unidad sigue siendo indexable y contactable.
