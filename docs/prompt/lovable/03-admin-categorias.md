# Lovable 03 · Admin de categorías

**Herramienta:** Lovable (chat)
**Historias:** EP2-01 (gestionar categorías)
**Depende de:** `lovable/02` (shell del admin), `supabase/03` (tabla categories).
**Bloquea:** `lovable/04` (el paso 3 del alta de vehículo asigna categoría), `lovable/06` (el catálogo público se agrupa por categoría).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-2-inventario.md (EP2-01) y E2-prediseno-interfaz.md
(A3). Vamos a construir la pantalla de categorías: es el eje de
presentación del catálogo, y el orden que se defina aquí es el orden
del menú y del catálogo público.
```

## Prompt

```
1. Lista reordenable arrastrando (drag and drop), mostrando nombre,
   conteo de vehículos, visibilidad (icono de ojo) y acción editar.
   Botón "Agregar categoría".
2. Al guardar el orden, actualiza `sort_order` de todas las categorías
   afectadas en una sola operación (no una petición por fila movida).
3. Editar categoría: nombre, slug, descripción, imagen, visible sí/no.
   - El slug se bloquea después de la primera publicación (o muestra
     una advertencia clara: "cambiarlo rompe las URLs indexadas") y su
     cambio requiere confirmación explícita — al renombrar el nombre
     visible, el slug NO cambia automáticamente (EP2-01).
   - Slug único por tenant: valida contra `categories_tenant_slug_uk`
     antes de guardar y muestra el mensaje "Ya existe una página con
     esa dirección" si choca.
4. No existe la acción "Eliminar": una categoría con vehículos
   asociados solo puede ocultarse (is_visible = false), nunca borrarse
   — ni siquiera si no tiene vehículos, para mantener consistencia con
   "no hay eliminar" en todo el admin (§7 del Documento Maestro).
5. Intentar ocultar una categoría con vehículos publicados pide
   confirmación explicando qué va a pasar: la categoría sale del menú y
   del sitemap, pero las fichas de sus vehículos siguen vivas y
   accesibles por su URL directa (una categoría oculta no despublica
   vehículos).
6. Precarga (si aún no existe desde el seed de supabase/03) las 6
   categorías de AFYSA en el orden dado, editable desde esta misma
   pantalla.
```

## Qué NO hacer

- No agregues un botón "Eliminar" ni siquiera para categorías vacías — la regla del proyecto es "no hay eliminar" en ninguna pantalla de inventario/categorías, y es más simple de razonar sin una excepción para el caso "sin vehículos".
- No permitas cambiar el slug sin el paso de confirmación explícita, ni lo cambies automáticamente al renombrar — es exactamente el escenario que EP2-01 marca como prohibido ("al renombrar, el slug no cambia salvo confirmación explícita").
- No ocultes una categoría con vehículos publicados sin avisar qué pasa con esas fichas — un vacío mudo aquí genera tickets de soporte innecesarios.

## Criterio de terminado

- El reordenamiento por arrastre persiste y se refleja en el mismo orden en el catálogo público (verificable una vez exista `lovable/06`).
- Cambiar el slug de una categoría exige confirmación explícita y nunca ocurre como efecto secundario de renombrar.
- No existe ningún botón de eliminar en la pantalla.
- Ocultar una categoría con vehículos publicados muestra la advertencia correcta antes de confirmar.
