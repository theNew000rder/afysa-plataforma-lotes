# E2 · Prediseño de interfaz
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E2 · Documento Maestro v3 · Piloto AFYSA**
Acompaña a `E2-wireframes.html`. Presupone E1 y `00-CONTRADICCIONES-Y-SUPUESTOS.md`.

---

## 0. Reglas del entregable

**Los wireframes son en escala de grises a propósito.** D9 establece que colores, tipografía y layout se definen en código al clonar cada tenant. Entregar un prediseño con paleta y tipografía sería prejuzgar una decisión que no le corresponde a este entregable y crearía la expectativa —falsa— de que esas cosas se ajustan desde el admin. Lo que E2 fija es **estructura, jerarquía, flujo, estados y validaciones**. Lo que E2 no fija es apariencia.

**Frontera de personalización, textual:**

| Lo edita el admin | Vive en código |
|---|---|
| Textos, fotos, videos, datos de contacto, categorías, vehículos, logo y favicon (S10) | Paleta, tipografía, escala tipográfica, espaciado, radios, sombras, layout, componentes |

**Mobile-first.** Breakpoints: base < 640 px, `sm` 640, `md` 768, `lg` 1024, `xl` 1280. Todo se diseña primero en 375 px de ancho. Objetivo táctil mínimo: 44×44 px.

**Accesibilidad como piso, no como extra:** contraste AA, foco visible por teclado, `alt` en toda imagen, formularios con `label` real (no placeholder como etiqueta), `prefers-reduced-motion` respetado.

---

## 1. Sistema de componentes compartidos

| Componente | Uso | Estados |
|---|---|---|
| `TarjetaVehiculo` | Catálogo, home, similares | normal, apartado, sin precio, sin foto (placeholder) |
| `EtiquetaEstado` | Tarjeta y ficha | Apartado (única visible en público) |
| `SelloConfianza` | Ficha | certificado, libre de gravamen, dictamen. **Solo se renderiza si está activo** |
| `BotonContacto` | Ficha, contacto, flotante | WhatsApp, teléfono, formulario. Todos disparan evento |
| `CampoFormulario` | Todos los formularios | normal, foco, error, deshabilitado, con ayuda |
| `EstadoVacio` | Todas las listas | icono + qué pasó + acción. Nunca un vacío mudo |
| `Paso` | Alta de vehículo | pendiente, activo, completo, con error |
| `TablaAdmin` | Inventario, leads | cargando (esqueleto), vacía, con filtros activos, con selección múltiple |
| `Toast` | Todo el admin | éxito, error, deshacer |

**Verbos consistentes:** el botón que dice *Publicar* produce un aviso que dice *Publicado*. *Guardar cambios*, no *Enviar*. *Marcar vendido*, no *Cambiar estado*.

---

# PARTE A · Sitio público

## P1 · Home

**Trabajo de la página:** que en 5 segundos se entienda qué vende este lote y se llegue al inventario.

Estructura vertical (móvil):
1. **Header** — logo, botón de menú, acceso directo a WhatsApp. Fijo al hacer scroll.
2. **Hero** — título, subtítulo, imagen de fondo, botón principal ("Ver inventario") y secundario ("Solicitar blindaje" si el módulo está activo). Textos editables.
3. **Categorías** — cuadrícula 2 columnas en móvil, 3 en escritorio, cada una con imagen, nombre y conteo de unidades disponibles.
4. **Vehículos destacados** — carrusel horizontal en móvil, cuadrícula 3×2 en escritorio. Máximo 6 (EP2-08).
5. **Propuesta de valor** — 3 o 4 bloques con icono y texto editable.
6. **Servicio especial** — franja con llamado a la página de blindaje. Solo si el módulo está activo.
7. **Contacto rápido** — WhatsApp, teléfono, horarios.
8. **Footer** — navegación, redes, dirección, aviso de privacidad, año.

**Estados vacíos:** sin destacados, el bloque muestra los últimos 6 publicados. Sin categorías con inventario, el bloque de categorías se oculta por completo en lugar de mostrar ceros.

**Regla SEO:** el `h1` es el título del hero, uno solo por página. Los nombres de categoría son `h2`.

---

## P2 · Catálogo y categoría

**Trabajo de la página:** filtrar hasta 3 o 4 candidatos sin frustración.

Estructura (móvil):
1. Migas de pan.
2. `h1` con el nombre de la categoría y conteo: "Camionetas Blindadas · 14 unidades".
3. **Barra de filtros** — botón "Filtrar" a ancho completo con contador de filtros activos. Abre panel inferior deslizable con: Marca (lista), Modelo (dependiente, se habilita al elegir marca), Nivel de blindaje (chips de selección múltiple). Pie del panel: "Limpiar" y "Ver N resultados".
4. **Chips de filtros activos** debajo de la barra, cada uno con una X.
5. **Cuadrícula** — 1 columna en móvil, 2 en `md`, 3 en `lg`.
6. Paginación o "Cargar más" con conteo total siempre visible.

En escritorio los filtros pasan a una columna lateral fija de 260 px a la izquierda.

**Tarjeta de vehículo:** foto de portada 4:3, etiqueta Apartado sobre la foto si aplica, marca modelo año, kilometraje, nivel de blindaje, precio o "Precio a consultar". Toda la tarjeta es el enlace.

**Estados:**
- Sin resultados por filtros: "Ninguna unidad coincide con estos filtros" + botón "Limpiar filtros" + enlace a la categoría completa.
- Categoría sin inventario: mensaje + enlace a otras categorías + botón de WhatsApp con texto "Busco un [categoría]".
- Cargando: 6 tarjetas esqueleto, no un giro en pantalla en blanco.

**Sin filtro de precio ni de año** (D15). Si el cliente lo pide en el piloto, es cambio de alcance, no un ajuste.

---

## P3 · Ficha de vehículo

**Trabajo de la página:** dar todo lo necesario para decidir contactar, y hacer el contacto trivial.

Estructura (móvil):
1. Migas de pan.
2. **Galería** — 4:3, deslizable con gestos, puntos indicadores, contador "3 / 18", toque para abrir visor a pantalla completa. Si hay video, es el primer elemento, con póster estático.
3. **Encabezado** — `h1` "Marca Modelo Año", versión debajo, etiqueta Apartado si aplica.
4. **Precio** — grande. O "Precio a consultar" con botón de contacto inmediato.
5. **Sellos de confianza** — fila de sellos activos (D16). Si ninguno está activo, la fila no existe.
6. **Botones de contacto** — WhatsApp primario a ancho completo, teléfono secundario, "Enviar mensaje" terciario.
7. **Ficha técnica** — grupos colapsables: Identificación, Mecánica, Blindaje. El primero abierto. **Los campos vacíos no se renderizan.**
8. **Descripción** — texto libre, con "Ver más" a partir de 5 líneas.
9. **Características destacadas** — lista con viñetas.
10. **Unidades similares** — 4 tarjetas de la misma categoría.
11. **Barra fija inferior** — al hacer scroll pasado el bloque 6, aparece una barra pegada abajo con precio y botón de WhatsApp. Es el elemento con más impacto en conversión de toda la ficha.

En escritorio: galería a la izquierda (60%), columna de compra a la derecha (40%, pegajosa), ficha técnica a ancho completo debajo.

**El VIN no aparece en ningún lugar** de esta página, ni en atributos ocultos (EP2-09).

**Estados:** una sola foto → sin puntos ni contador. Sin foto → placeholder con logo del lote; una ficha sin fotos no debería poder publicarse (EP2-02).

---

## P4 · Solicitud de blindaje

**Trabajo de la página:** ranquear por sí sola y capturar solicitudes. Es el servicio core de AFYSA, no una sección secundaria (§5).

Estructura:
1. Hero propio con `h1` del servicio.
2. Qué es y por qué importa — texto editable.
3. **Niveles de blindaje** — tarjetas comparativas por nivel: contra qué protege, uso típico. Contenido editable.
4. Proceso — pasos numerados (aquí la numeración sí codifica una secuencia real).
5. Galería de trabajos.
6. **Formulario** (S3) — nombre, teléfono/WhatsApp, correo, marca, modelo, año del vehículo a blindar, nivel deseado (lista), comentarios, checkbox de consentimiento con enlace al aviso.
7. Preguntas frecuentes en acordeón.
8. Contacto directo.

**Validaciones:** nombre ≥ 3 caracteres; teléfono con formato mexicano de 10 dígitos o E.164; correo válido; año entre 1990 y el año en curso + 1; consentimiento obligatorio. Errores debajo del campo, en texto, no solo en color.

**Éxito:** el formulario se sustituye por una confirmación con el tiempo de respuesta esperado y un botón de WhatsApp por si prefieren no esperar.

---

## P5 · Nosotros

Encabezado, texto editable en bloques libres, imágenes, datos de la empresa (años de operación, unidades vendidas — editables), llamado a inventario. Sin plantilla rígida: es la página que más varía entre lotes.

## P6 · Contacto

Mapa con carga diferida, dirección, teléfonos, WhatsApp, horarios por día con el día actual resaltado, formulario de contacto general (nombre, teléfono, correo, mensaje, consentimiento). En móvil el mapa va después de los datos, no antes.

## P7 · Aviso de privacidad

Documento de una columna, ancho de lectura máximo 70 caracteres, índice de secciones anclado en escritorio, fecha de última actualización visible arriba.

## P8 · Error 404

`h1` "Esta página no existe", buscador, lista de categorías, últimos 4 vehículos publicados, botón a la home. Nunca un callejón sin salida.

## P9 · Mantenimiento (tenant suspendido)

Página estática con logo y un mensaje neutro. HTTP 503 con `Retry-After` (EP1-02). No expone el motivo de la suspensión.

---

# PARTE B · Panel de administración

## Estructura general

**Escritorio:** sidebar fijo de 240 px + área de trabajo. **Móvil:** sidebar colapsado en cajón lateral, con botón de menú en la barra superior. El admin se usa mucho desde el celular en el estacionamiento — el alta de vehículo y el cambio de estado deben funcionar completos en 375 px.

Sidebar (§6, en este orden):
```
[logo del lote]
Panel
Inventario
  · Categorías
  · Vehículos
Contenido
  · Nosotros
  · Contacto
  · Servicios especiales      (solo si está activo)
Leads
Ajustes
Créditos AI
───────────────
[usuario] · Cerrar sesión
```
**No hay ninguna entrada de "Diseño", "Apariencia" o "Tema"** (D9).

---

## A0 · Login

Ruta no obvia (D4). Tarjeta centrada con logo, correo, contraseña, "Entrar", "Olvidé mi contraseña". Sin enlace de registro. Error genérico: "Correo o contraseña incorrectos" — nunca revela si la cuenta existe. Tras 5 fallos, mensaje de bloqueo temporal con tiempo restante. `noindex` en el head, ausente de `robots.txt` (C4).

---

## A1 · Panel (dashboard)

Trabajo de la pantalla: contestar "¿esto me está sirviendo?" sin que nadie tenga que pedir un reporte.

Fila 1, cuatro tarjetas con comparativo contra el mes anterior:
- **Leads del mes** (con datos de contacto — S8)
- **Intenciones de contacto** (WhatsApp + teléfono, etiquetadas como tales)
- **Vistas de fichas**
- **Frescura del inventario** — % revisado en 7 días (KPI 2)

Fila 2:
- **Vehículos más vistos** — top 10 con vistas, intenciones y leads por unidad.
- **Leads recientes** — últimos 5 con acceso directo.

Fila 3:
- Gráfica de leads y vistas por día del mes.
- **Tiempo promedio de publicación** (KPI 1) y saldo de créditos.

Selector de rango arriba a la derecha. **Estado vacío del mes 1:** en lugar de ceros, un texto que explique que la medición empieza al publicar la primera unidad y qué se verá aquí.

---

## A2 · Inventario · Vehículos

Barra superior: buscador, filtros (estado, categoría, marca, blindado, consignación, frescura), botón primario "Agregar vehículo".

Tabla en escritorio: portada · Marca Modelo Año · Precio · Estado · Vistas · Leads · Última revisión · acciones (⋯). En móvil, la tabla se convierte en tarjetas apiladas con las mismas acciones.

Menú de acciones por fila: Editar · Duplicar · Marcar revisado · Cambiar estado · Ver ficha pública. **No hay "Eliminar"** (§7).

Selección múltiple → barra flotante con "Marcar revisado" y "Cambiar estado" en lote.

Indicadores de frescura: sin marca hasta 7 días, punto ámbar de 7 a 21, punto rojo después (EP2-12).

**Estados:** vacío inicial → ilustración + "Aún no hay vehículos" + botón "Agregar el primero". Sin resultados por filtros → botón "Limpiar filtros". Cargando → 8 filas esqueleto.

---

## A3 · Inventario · Categorías

Lista reordenable arrastrando, con nombre, conteo de unidades, visibilidad (ojo) y editar. Botón "Agregar categoría". El orden aquí es el orden del sitio público.

Editar categoría: nombre, slug (bloqueado con aviso "cambiarlo rompe las URLs indexadas"), descripción, imagen, visible sí/no.

Intentar ocultar una categoría con vehículos publicados pide confirmación explicando qué pasa con esas fichas. **Eliminar no existe.**

---

## A4 · Alta y edición de vehículo (5 pasos)

Objetivo: menos de 5 minutos sin contar fotos (KPI 1). El diseño lo consigue con dos reglas: **los 8 campos obligatorios caben en los pasos 1 y 3**, y **todo lo opcional está colapsado**.

Encabezado fijo: nombre en construcción, indicador de guardado ("Guardado hace 3 s"), botón "Publicar" (deshabilitado hasta cumplir mínimos, con tooltip que lista lo que falta).

Barra de pasos siempre visible y navegable hacia atrás.

**Paso 1 · Identificación y mecánica**
Marca* (combobox con "Agregar marca") → Modelo* (dependiente, con "Agregar modelo") → Versión/trim → Año* → Kilometraje* → Transmisión → Combustible → Color exterior → Color interior → *[Ver más: motor, tracción]*.
Validaciones: año entre 1950 y en curso + 1; kilometraje entero, 0 a 999,999, con separador de miles automático.

**Paso 2 · Blindaje**
Interruptor "¿Está blindado?" al inicio. En "No", el paso se marca completo y se salta. En "Sí": Nivel* (lista cerrada), Blindadora (combobox), Origen (planta / post-venta), Certificación o dictamen (sí/no + institución).

**Paso 3 · Comercial**
Precio* en MXN con separador automático → interruptor "Precio a consultar" (al activarlo, el campo de precio se atenúa) → Categoría* (una principal, opción de agregar secundarias) → Estado (disponible por default) → Destacado → **En consignación** (interno, S7) → *[Ver más: VIN interno, banderas de confianza D16]*.
El campo de VIN lleva la leyenda "Uso interno. Nunca se muestra en el sitio."

**Paso 4 · Fotos y video**
Zona de arrastrar y soltar, subida múltiple con progreso por archivo. Cuadrícula reordenable; la primera lleva la etiqueta "Portada". Por foto: reordenar, texto alternativo, eliminar, y (cuando la Épica 5 exista) "Procesar con AI" con su costo en créditos visible antes de confirmar.
Video: generar slideshow o pegar enlace de YouTube.
Nota permanente: "Las fotos originales siempre se conservan."

**Paso 5 · Descripción y publicación**
Descripción* (con contador de caracteres y sugerencia de 150 a 400), características destacadas (lista con agregar/quitar), y un **resumen de publicación** que muestra en verde lo cumplido y en ámbar lo faltante, con enlaces al paso correspondiente. Botones: "Guardar borrador" y "Publicar".

**Salir con cambios sin guardar:** no hay diálogo de confirmación porque el guardado es automático desde el primer campo válido. El vehículo existe como borrador desde ese momento (EP2-02).

---

## A5 · Detalle de vehículo

Cabecera con portada, nombre, estado, y acciones: Editar, Duplicar, Marcar revisado, Ver ficha pública, Cambiar estado.
Pestañas: **Resumen** (todos los campos en solo lectura) · **Historial** (línea de tiempo de cambios de estado con usuario, fecha y nota — `vehicle_status_history`) · **Medición** (vistas, intenciones y leads de esta unidad).

Cambiar a "Vendido" abre un diálogo que dice literalmente lo que va a pasar: la ficha sale del sitio, su URL redirige a la categoría y pierde el destacado. Con campo de nota opcional.

---

## A6 · Revisión de fotos procesadas (Épica 5)

Cola de trabajo aparte del alta, no dentro de ella (ver el riesgo de la Épica 5). Lista de fotos pendientes agrupadas por vehículo. Al abrir: comparador lado a lado con divisor deslizable, zoom sincronizado. Acciones: **Aprobar** · **Rechazar — alteró el vehículo** (repone crédito) · **Rechazar — mala calidad** (no repone). "Volver al original" siempre disponible y gratuito. No existe "Aprobar todas".

---

## A7 · Leads

Barra superior: buscador (nombre, teléfono, correo), filtros (estado, origen, rango de fechas, vehículo), contador del mes, botón "Exportar CSV".

Tabla: fecha · nombre · teléfono · correo · origen · vehículo · estado. Los leads en estado `nuevo` llevan un punto a la izquierda. El estado se cambia desde la propia fila con un selector, sin abrir el detalle.

Cajón lateral de detalle: datos completos, mensaje original, campos del servicio si es solicitud de blindaje, vehículo de interés con enlace, selector de estado, y notas acumulativas con fecha y autor. Botón de WhatsApp que abre la conversación con ese teléfono.

**Estado vacío:** "Aún no hay leads. Aparecerán aquí cuando alguien llene un formulario del sitio." Con enlace al panel para ver vistas e intenciones mientras tanto.

---

## A8 · Contenido · Nosotros y Contacto

Formularios por sección (§6), no un constructor de páginas.
**Nosotros:** título, texto en bloques, imágenes, datos de la empresa. Vista previa en pestaña aparte.
**Contacto:** dirección, coordenadas (con mapa para arrastrar el marcador), teléfonos (lista), WhatsApp, correo, horarios por día con casilla de "cerrado", redes sociales.

## A9 · Contenido · Servicios especiales

Solo visible si el módulo está activo (EP1-08). Formulario del servicio: nombre, slug, encabezado, descripción, niveles ofrecidos (lista editable), pasos del proceso, galería, preguntas frecuentes, y configuración de los campos del formulario. Interruptor de publicación con aviso de que apagarlo retira la página del sitio y del sitemap.

## A10 · Ajustes

Pestañas: **Sitio** (nombre, título y descripción por default para SEO, logo, favicon — S10) · **Contacto** (WhatsApp, teléfonos, correos de aviso de leads) · **Legal** (aviso de privacidad editable) · **Cuentas** (usuarios del tenant, invitar, desactivar).
**Ninguna pestaña de apariencia** (D9). Si el cliente la busca, el vacío es intencional y así se le explica en la capacitación.

## A11 · Créditos AI

Saldo grande arriba, consumo del mes, tabla de movimientos (fecha, operación, vehículo, usuario, créditos, saldo resultante), y las reposiciones marcadas con su motivo. Botón "Solicitar más créditos" que abre WhatsApp con el operador.

---

## 2. Validaciones transversales

| Campo | Regla | Mensaje |
|---|---|---|
| Correo | Formato válido | "Revisa el correo, parece incompleto" |
| Teléfono MX | 10 dígitos o E.164 | "Ingresa 10 dígitos, sin espacios" |
| Año | 1950 a en curso + 1 | "El año debe estar entre 1950 y 2027" |
| Kilometraje | 0 a 999,999 | "Ingresa solo números" |
| Precio | > 0 si no es "a consultar" | "Ingresa un precio o marca 'a consultar'" |
| Consentimiento | Obligatorio | "Necesitamos tu consentimiento para contactarte" |
| Slug | Único por tenant | "Ya existe una página con esa dirección" |

**Los errores no se disculpan y no son vagos:** dicen qué pasó y cómo arreglarlo. Los errores de formulario aparecen al salir del campo, no mientras se escribe.

---

## 3. Qué revisar en `E2-wireframes.html`

El archivo contiene los esquemas de: Home, Catálogo, Ficha, Solicitud de blindaje, Contacto, 404, Login, Panel, Inventario, Alta en 5 pasos, Detalle con historial, Revisión de fotos AI, Leads y Ajustes. Cada bloque lleva su etiqueta de componente y sus notas de estado. Se ve en móvil y en escritorio; el conmutador de la parte superior cambia el ancho de la vista.
