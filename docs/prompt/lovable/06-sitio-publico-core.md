# Lovable 06 · Sitio público: home, catálogo, ficha, URLs

**Herramienta:** Lovable (chat)
**Historias:** EP3-01 (home), EP3-02 (catálogo con filtros), EP3-03 (ficha de vehículo), EP3-04 (URL limpia y estable)
**Depende de:** `lovable/04` y `05` (necesita vehículos reales publicados para probarse), `supabase/04` (RLS pública ya verificada).
**Bloquea:** `claude-code/02` (el pre-rendering necesita fichas reales de esta parte para probarse — recuerda el "adelanto obligatorio": en cuanto existan 3 fichas reales aquí, dispara esa verificación, no esperes a terminar todo `lovable/`).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-3-sitio-publico-seo.md (EP3-01 a EP3-04) y
E2-prediseno-interfaz.md (P1, P2, P3) + E2-wireframes.html. Todo el
texto de estas páginas es editable desde el admin (content_blocks,
site_settings) — el layout, no. Todas las consultas de estas páginas
usan el cliente `anon` de Supabase: no debes ver nada que la RLS
pública no permita.
```

## Prompt

```
**Home (EP3-01, P1)**, estructura vertical móvil:
1. Header: logo, botón de menú, acceso directo a WhatsApp. Fijo al
   hacer scroll.
2. Hero: título, subtítulo, imagen, CTA principal ("Ver inventario") y
   secundario ("Solicitar blindaje" solo si `tenants.services_enabled`
   es true) — todo editable vía content_blocks(page='home').
3. Categorías: cuadrícula 2 columnas móvil / 3 escritorio, imagen +
   nombre + conteo de disponibles. Si ninguna categoría tiene
   inventario, el bloque se OCULTA por completo (no muestra ceros).
4. Vehículos destacados: carrusel móvil / cuadrícula 3×2 escritorio,
   máximo 6. Si no hay destacados, muestra los últimos publicados en su
   lugar (nunca un bloque vacío).
5. Propuesta de valor: 3-4 bloques icono+texto editables.
6. Franja de servicio especial (solo si el módulo está activo).
7. Contacto rápido: WhatsApp, teléfono, horarios (desde site_settings).
8. Footer: navegación, redes, dirección, aviso de privacidad, año.
`h1` = título del hero, único en la página. Nombres de categoría = `h2`.

**Catálogo y categoría (EP3-02, P2)**:
1. Migas de pan, `h1` con nombre de categoría + conteo ("Camionetas
   Blindadas · 14 unidades").
2. Filtros: marca → modelo (dependiente, se habilita al elegir marca),
   nivel de blindaje (chips múltiples). SIN filtro de precio ni de año
   (D15 — si en algún punto piden agregarlo, es cambio de alcance, no
   lo agregues por iniciativa propia). En móvil, panel inferior
   deslizable con botón "Filtrar" y contador de activos; en escritorio,
   columna lateral fija de 260px.
3. Chips de filtros activos con X para quitar cada uno.
4. Cuadrícula: 1 columna móvil, 2 en `md`, 3 en `lg`. Tarjeta: portada
   4:3, etiqueta "Apartado" sobre la foto si aplica, marca modelo año,
   kilometraje, nivel de blindaje, precio o "Precio a consultar". Toda
   la tarjeta es el enlace.
5. Los filtros se reflejan como parámetros de consulta en la URL, y
   toda URL con filtros lleva `canonical` hacia la categoría SIN
   filtros (evita contenido duplicado — esto alimenta lovable/07).
6. Estados: sin resultados por filtros ("Ninguna unidad coincide" +
   "Limpiar filtros" + enlace a la categoría completa), categoría sin
   inventario (mensaje + enlace a otras categorías + botón WhatsApp con
   texto "Busco un [categoría]"), cargando (6 tarjetas esqueleto).
7. Paginación o "Cargar más" con conteo total siempre visible.

**Ficha de vehículo (EP3-03, P3)**:
1. Migas de pan.
2. Galería 4:3 deslizable con gestos, puntos indicadores, contador
   "3/18", visor a pantalla completa al tocar. Video primero si existe,
   con póster estático.
3. `h1` "Marca Modelo Año", versión debajo, etiqueta Apartado si aplica.
4. Precio grande, o "Precio a consultar" con botón de contacto
   inmediato.
5. Sellos de confianza: fila de sellos ACTIVOS únicamente (certificado,
   libre de gravamen, dictamen) — si ninguno está activo, la fila no
   existe (un sello gris "no disponible" resta credibilidad).
6. Botones de contacto: WhatsApp primario ancho completo, teléfono
   secundario, "Enviar mensaje" terciario (el tracking de estos botones
   se conecta en lovable/09; por ahora deja los botones funcionales sin
   el evento, y anota el pendiente).
7. Ficha técnica en grupos colapsables (Identificación, Mecánica,
   Blindaje — el primero abierto). Los campos vacíos NO se renderizan
   (una fila "Tracción: —" resta credibilidad, EP3-03 es explícito).
8. Descripción con "Ver más" a partir de 5 líneas.
9. Características destacadas en lista con viñetas.
10. Unidades similares: 4 tarjetas de la misma categoría (mejora
    indexación por enlaces internos).
11. Barra fija inferior: aparece al hacer scroll pasado el bloque 6,
    con precio y botón de WhatsApp — es el elemento de mayor impacto en
    conversión de toda la ficha, no lo omitas ni lo hagas opcional.
    En escritorio: galería 60% izquierda, columna de compra 40% derecha
    (pegajosa/sticky), ficha técnica a ancho completo debajo.
El VIN no debe aparecer en NINGÚN lugar de esta página, ni en atributos
ocultos ni en el HTML fuente — verifícalo buscando el valor del VIN de
un vehículo de prueba en el código fuente renderizado.

**URL limpia y estable (EP3-04)**:
- Vehículo: `/vehiculos/{marca}-{modelo}-{año}-{nivel-si-aplica}-
  {id-corto}`, plano (no anidado bajo categoría, S12). Sin mayúsculas,
  sin acentos, sin caracteres especiales, sin barra final — usa la
  función `slugify()` que ya existe en el proyecto Supabase
  (`supabase/02`) como referencia de las reglas de normalización.
- El slug se genera al crear y NO cambia al editar campos.
- Categoría: `/{slug-categoria}`. Servicio especial:
  `/{slug-servicio}` (se conecta en lovable/08).
```

## Qué NO hacer

- No agregues un filtro de precio ni de año al catálogo — es una decisión cerrada (D15); si el filtro parece obviamente útil, sigue sin ser tuyo decidirlo aquí.
- No renderices campos vacíos de la ficha técnica con un placeholder tipo "—" o "No disponible" — deben desaparecer del todo, no mostrarse vacíos.
- No anides la URL del vehículo bajo su categoría (`/categoria/slug-vehiculo`) — S12 es explícito: la URL es plana para que un cambio de categoría no la rompa.
- No muestres el VIN en ningún atributo `data-*`, comentario HTML, o prop pasada al cliente aunque esté oculta visualmente — "nunca público" significa que no debe salir en el HTML entregado al navegador, ni siquiera invisible.

## Criterio de terminado

- Home, catálogo y ficha funcionan con datos reales de al menos 3 vehículos publicados (necesarios para el adelanto de `claude-code/02`).
- Buscar el VIN de un vehículo de prueba en "Ver código fuente" de su ficha pública no devuelve ningún resultado.
- Las URLs de vehículo siguen el formato plano de EP3-04 y no cambian al editar campos no relacionados con el slug.
- Los estados vacíos (sin destacados, categoría sin inventario, sin resultados de filtro) se comportan según lo descrito, verificado manualmente con datos de prueba.
