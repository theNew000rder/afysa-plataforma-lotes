# Lovable 05 · Gestión de inventario: lista, historial, galería, frescura

**Herramienta:** Lovable (chat)
**Historias:** EP2-06 (estado, publicación e historial), EP2-07 (galería ordenable), EP2-08 (vehículos destacados), EP2-10 (inventario histórico completo), EP2-12 (marcar revisado y frescura), EP2-13 (video del vehículo), EP2-14 (bandera de consignación, vista de filtro)
**Depende de:** `lovable/04` (el wizard ya crea vehículos), `supabase/04` y `supabase/05` (vehicles, media, vehicle_status_history).
**Bloquea:** `lovable/06` (el sitio público consume el mismo inventario), `lovable/09` (columnas de vistas/leads en esta lista dependen del tracking).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-2-inventario.md (EP2-06 a EP2-14) y
E2-prediseno-interfaz.md (A2, A5). El wizard de alta ya existe
(lovable/04). Este prompt construye todo lo que pasa DESPUÉS de crear
un vehículo: verlo en la lista, cambiarle el estado, ver su historia,
ordenar sus fotos, y mantener el inventario "fresco".
```

## Prompt

```
1. Lista de inventario (A2): buscador libre (marca, modelo, año, VIN —
   el VIN es buscable en el admin aunque nunca sea público, EP2-10),
   filtros (estado incluido vendido, categoría, marca, blindado,
   consignación, frescura, rango de fechas), botón primario "Agregar
   vehículo" (abre lovable/04).
   Columnas: portada · marca modelo año · precio · estado · vistas ·
   leads · última revisión · acciones. En móvil, tarjetas apiladas con
   las mismas acciones (el admin se usa mucho desde el celular en el
   estacionamiento).
   Menú de acciones por fila: Editar · Duplicar · Marcar revisado ·
   Cambiar estado · Ver ficha pública. NO existe "Eliminar".
   Selección múltiple → barra flotante con "Marcar revisado" y "Cambiar
   estado" en lote.
   Indicadores de frescura (EP2-12): sin marca hasta 7 días desde
   `reviewed_at`, punto ámbar de 7 a 21 días, punto rojo después.
   Ordenable por fecha de alta, precio y vistas. Paginación o scroll
   infinito con conteo total (EP2-10).
   Estados: vacío inicial ("Aún no hay vehículos" + "Agregar el
   primero"), sin resultados por filtros (botón "Limpiar filtros"),
   cargando (8 filas esqueleto).

2. Detalle de vehículo (A5): cabecera con portada, nombre, estado,
   acciones (Editar, Duplicar, Marcar revisado, Ver ficha pública,
   Cambiar estado). Pestañas:
   - Resumen: todos los campos en solo lectura.
   - Historial: línea de tiempo de `vehicle_status_history` (estado
     anterior, nuevo, usuario, fecha, nota) — es exclusivamente lectura
     del admin, nunca se muestra en público (EP2-06).
   - Medición: vistas, intenciones y leads de esta unidad, leyendo de
     `v_vehicle_metrics` (queda enlazado con lovable/09 cuando el
     tracking exista; si aún no existe, muestra el estado vacío
     correspondiente en vez de ceros sin contexto).
   Cambiar a "Vendido" abre un diálogo que dice literalmente qué va a
   pasar (sale del sitio, su URL redirige a la categoría, pierde el
   destacado), con campo de nota opcional, y requiere confirmación
   explícita porque es irreversible desde el punto de vista de SEO.

3. Galería ordenable (EP2-07): subida múltiple arrastrar y soltar con
   progreso por archivo, formatos JPG/PNG/WEBP/HEIC con límite por
   archivo y por vehículo (define y muestra el límite con un mensaje
   claro al excederlo). Reordenar arrastrando; posición 1 = portada
   (catálogo, ficha, Open Graph). Conversión a WEBP con variantes
   responsivas para el público — el original sube y se conserva siempre
   en el bucket privado de `supabase/05`; `display_path` apunta a la
   variante pública. Eliminar una foto pide confirmación y no borra el
   original de inmediato: usa `media.deleted_at` (papelera de 30 días),
   no un borrado físico del bucket. Texto alternativo por defecto "marca
   modelo año — foto N", editable.

4. Video (EP2-13): campo para enlace de YouTube, o el resultado
   generado por la Épica 5 (lovable/11) cuando exista. Un video
   principal por vehículo, mostrado como primer elemento de la
   galería con póster estático — no debe bloquear el LCP de la ficha
   pública (relevante también para EP3-15).

5. Destacados (EP2-08): toggle en la ficha y acción rápida desde la
   lista. Máximo configurable (default 6); al superarlo, el sistema
   avisa cuál sacar en vez de simplemente rechazar la acción. Marcar
   'vendido' retira el destacado automáticamente (ya lo hace el
   trigger del backend — verifica que la UI refleje el cambio sin
   necesitar un refresco manual).

6. Marcar revisado y frescura (EP2-12): botón "Marcar revisado" en la
   ficha y acción masiva desde la lista. Guarda `reviewed_at` y el
   usuario. El dashboard de frescura vive en lovable/10, pero el
   indicador ámbar/rojo de esta lista debe ser consistente con la
   misma definición (7 y 21 días).
```

## Qué NO hacer

- No implementes "Eliminar" en ningún menú de esta pantalla, ni siquiera como acción oculta o de "solo operador" — la regla es que no existe, punto (§7 del Documento Maestro; el backend además lo rechaza con un trigger).
- No borres el archivo original del bucket al eliminar una foto desde la UI — usa la papelera de 30 días (`media.deleted_at`); el borrado físico es un proceso aparte (fuera de alcance de este prompt) que corre después de ese plazo.
- No muestres el historial de estados (`vehicle_status_history`) en ninguna vista pública ni la expongas en una API accesible por el rol `anon` — revela ventas y fechas, y la RLS de `supabase/04` ya lo protege; no lo reexpongas por error en una consulta del cliente que ignore esa restricción.

## Criterio de terminado

- La lista de inventario muestra el histórico completo (incluidos vendidos) con todos los filtros funcionando, y la paginación mantiene un conteo total visible.
- Cambiar a "vendido" muestra el diálogo de advertencia, requiere confirmación, y el resultado (fuera del sitio, redirect, destacado retirado) es verificable en la ficha pública una vez exista `lovable/06`.
- La galería permite subir, reordenar y eliminar (con papelera) fotos, y la portada siempre es la posición 1.
- "Marcar revisado" actualiza el indicador de frescura de forma inmediata y consistente entre la lista y el detalle.
