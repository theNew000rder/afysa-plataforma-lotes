# Lovable 04 · Alta y edición de vehículo en 5 pasos

**Herramienta:** Lovable (chat)
**Historias:** EP2-02 (alta de vehículo en pasos — KPI 1), EP2-03 (catálogo normalizado de marcas y modelos), EP2-04 (atributos de blindaje), EP2-05 (precio y visibilidad), EP2-09 (banderas de confianza y VIN interno), EP2-11 (duplicar vehículo)
**Depende de:** `lovable/03` (categorías), `supabase/04` (tabla vehicles y sus reglas de negocio en base de datos).
**Bloquea:** `lovable/05` (gestión del inventario ya creado), `lovable/06` (el sitio público muestra lo que se publica aquí).

Esta es la historia de la ruta crítica (E1: "las dos historias cuyo retraso mueve la fecha de lanzamiento son EP3-10 y EP2-02"). El objetivo de menos de 5 minutos se logra con dos reglas de diseño, no con velocidad de tipeo: **los 8 campos obligatorios caben en los pasos 1 y 3, y todo lo opcional está colapsado por default.**

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-2-inventario.md (EP2-02 a EP2-05, EP2-09, EP2-11) y
E2-prediseno-interfaz.md (A4, wizard de 5 pasos). El backend ya valida
las reglas de negocio duras (constraints y triggers en la tabla
vehicles) — este prompt es sobre la experiencia del formulario, no
sobre reinventar esas validaciones en el cliente, aunque sí hay que
espejarlas para dar feedback inmediato sin esperar el error del
servidor.
```

## Prompt

```
Construye el wizard de alta/edición de vehículo, 5 pasos, con:

Encabezado fijo: nombre en construcción, indicador de guardado
("Guardado hace 3 s" — autoguardado desde el primer campo válido, sin
diálogo de "salir sin guardar" porque el vehículo ya existe como
`borrador` en ese momento), botón "Publicar" deshabilitado hasta
cumplir los 8 mínimos con tooltip que lista exactamente qué falta.
Barra de pasos siempre visible y navegable hacia atrás.

**Paso 1 · Identificación y mecánica**
- Marca* : combobox con búsqueda contra `brands` del tenant; escribir
  filtra, no crea. Botón explícito "Agregar marca" si no existe (crea
  la fila y la deja disponible para futuras capturas — EP2-03).
- Modelo* : combobox dependiente de la marca elegida, mismo patrón de
  "Agregar modelo" contra `models`.
- Versión/trim: texto libre (a propósito, EP2-03 — no lo normalices).
- Año* : validado entre 1950 y el año en curso + 1.
- Kilometraje* : entero 0–999,999 con separador de miles automático.
- Transmisión, combustible, color exterior, color interior.
- Colapsado bajo "Ver más": motor, tracción.

**Paso 2 · Blindaje** (se salta automáticamente si `is_armored = false`)
- Interruptor "¿Está blindado?" al inicio.
- En "Sí": Nivel* (combobox contra `armor_levels` activos, lista
  cerrada — no permite "Agregar" libre, a diferencia de marca/modelo,
  porque EP2-04 la define como lista cerrada pendiente de confirmar con
  AFYSA), Blindadora (combobox contra `armorers` con opción de
  agregar), Origen (planta / post-venta), Certificación o dictamen
  (sí/no + institución).
- Espeja la constraint del servidor (`vehicles_armor_rule`): si
  `is_armored` es true, Nivel es obligatorio antes de avanzar.

**Paso 3 · Comercial**
- Precio* en MXN con separador automático (currency queda fijo en MXN
  en la interfaz; la BD ya tiene el default).
- Interruptor "Precio a consultar" (EP2-05): al activarlo, atenúa el
  campo de precio; el mínimo para publicar es precio O "a consultar",
  no ambos.
- Categoría* : una principal (combobox contra `categories` visibles)
  con opción de agregar secundarias.
- Estado: disponible por default.
- Destacado (toggle).
- "En consignación" (checkbox interno, EP2-14 — nunca visible en
  público, con su propio tooltip explicando que es solo para el
  inventario del admin).
- Colapsado bajo "Ver más": VIN interno (con la leyenda literal "Uso
  interno. Nunca se muestra en el sitio." — EP2-09), banderas de
  confianza (certificado, libre de gravamen, dictamen disponible).

**Paso 4 · Fotos y video**
- Placeholder de esta versión: deja el punto de entrada de subida de
  fotos y video conectado a los buckets de Storage de `supabase/05`
  (arrastrar y soltar, progreso por archivo, reordenar, portada = foto
  1). El detalle completo de galería vive en `lovable/05` — aquí basta
  con que el wizard permita avanzar habiendo subido al menos 1 foto
  (mínimo para publicar).

**Paso 5 · Descripción y publicación**
- Descripción* con contador de caracteres (sugerencia 150–400).
- Características destacadas: lista con agregar/quitar.
- Resumen de publicación: verde lo cumplido, ámbar lo faltante, con
  enlaces al paso correspondiente.
- Botones "Guardar borrador" y "Publicar" (deshabilitado hasta cumplir
  los 8 mínimos: marca, modelo, año, kilometraje, categoría, precio o
  "a consultar", ≥1 foto, descripción).

**Duplicar vehículo (EP2-11)**, acción disponible desde la lista de
inventario (se conecta a `lovable/05`, impleméntala aquí porque abre
este mismo wizard):
- Copia todos los campos técnicos, comerciales y de contenido.
- NO copia: VIN, fotos, video, estado (nace `borrador`), historial,
  destacado.
- Abre directamente en el paso 1 para corregir.

**Medición del KPI 1 (EP2-02):** el tiempo entre `draft_started_at` y
`published_at` ya lo calcula la vista `v_publish_time` del backend
(supabase/08) — no lo recalcules en el cliente ni con un cronómetro de
JavaScript; solo asegúrate de no crear el registro de `vehicles` hasta
el primer campo realmente válido (para no inflar el tiempo con
segundos de exploración antes de escribir nada).
```

## Qué NO hacer

- No permitas crear marca/modelo escribiendo libremente sin pasar por el botón "Agregar" — el objetivo de EP2-03 es evitar variantes como "BMW"/"Bmw"/"B.M.W." en el filtro público; un combobox que auto-crea al perder el foco reintroduce el problema.
- No conviertas el paso 2 (Blindaje) en obligatorio para vehículos no blindados — debe saltarse automáticamente y marcarse completo sin pedir nada.
- No dupliques en el cliente ninguna regla que ya vive como constraint en `vehicles` (armor_rule, price_rule, sold_rule) de forma que puedan desincronizarse — el cliente da feedback inmediato, pero la fuente de verdad de la regla es el servidor; si el servidor rechaza algo que el cliente aceptó, muestra el error real, no lo silencies.
- No agregues un diálogo de confirmación al salir del wizard con cambios "sin guardar" — no existen cambios sin guardar: el autoguardado empieza desde el primer campo válido (EP2-02 es explícito en esto).

## Criterio de terminado

- Una persona sin conocimientos técnicos puede publicar un vehículo no blindado en menos de 5 minutos sin contar fotos, cumpliendo únicamente los 8 mínimos.
- El paso 2 se salta correctamente para vehículos no blindados y se vuelve obligatorio para blindados.
- Duplicar un vehículo produce un borrador limpio en el paso 1, sin VIN/fotos/historial copiados.
- El botón Publicar permanece deshabilitado con un tooltip preciso hasta cumplir los 8 mínimos, verificado probando cada campo faltante uno por uno.
