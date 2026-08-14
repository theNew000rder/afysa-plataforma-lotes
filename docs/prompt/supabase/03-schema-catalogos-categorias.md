# Supabase 03 · Catálogos normalizados y categorías

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP2-01 (categorías), EP2-03 (marcas y modelos), EP2-04 (niveles de blindaje y blindadoras)
**Depende de:** `supabase/02`.
**Bloquea:** `supabase/04` (vehicles referencia brands, models, armor_levels, armorers, categories).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (secciones 3 y 4) y E1-epica-2-inventario.md.
Vamos a crear los catálogos normalizados (marcas, modelos, niveles de
blindaje, blindadoras) y las categorías de presentación. Todos llevan
tenant_id aunque en fase A haya un solo tenant, por D3.
```

## Prompt

```
Usando el Supabase MCP, en una nueva migración:

1. Crea brands, models (con su FK a brands y el índice
   models_brand_idx para el filtro dependiente marca→modelo de D15),
   armor_levels y armorers, exactamente como en la sección 3 de
   E3-schema.sql, incluidos los índices únicos compuestos por tenant.
2. Crea categories con su trigger `categories_touch` para updated_at,
   y los dos índices (categories_tenant_slug_uk,
   categories_tenant_order_idx parcial sobre is_visible).
3. Habilita RLS en las 5 tablas y crea las políticas de las secciones
   11.2 y 11.3: *_admin (CRUD solo del tenant propio) y *_public
   (lectura anon, brands_public/models_public sin filtro adicional,
   armor_levels_public filtrando también is_active, categories_public
   filtrando también is_visible). Todas las *_public deben exigir
   tenant_is_live(tenant_id).
4. Precarga (seed, sección 15 de E3-schema.sql) las categorías de
   AFYSA en el orden dado: Autos Blindados, Camionetas Blindadas, Pick
   Up's Blindadas, Autos Clásicos, Vehículos sin Blindaje, Lanchas y
   Motos. Usa el tenant_id real de AFYSA creado en supabase/02.
5. Dejа pendiente de confirmar con el cliente (no la inventes tú): la
   lista final de niveles de blindaje. Precarga la lista propuesta en
   el Documento Maestro (III, IIIA, IV, V, VR4, VR6, VR7, VR9) con
   sort_order correlativo, pero deja una nota clara en tu resumen de
   que EP2-04 exige confirmarla con AFYSA antes de publicar el primer
   vehículo blindado real.
6. Verifica: como usuario anónimo, seleccionar de brands/models/
   armor_levels/categories con el tenant en estado 'borrador' debe
   devolver cero filas (porque tenant_is_live exige 'activo'); cambia
   el tenant a 'activo' temporalmente para confirmar que sí devuelve
   filas, y regrésalo a 'borrador' al terminar la prueba.
```

## Qué NO hacer

- No conviertas `armor_levels.code` en un `ENUM` de Postgres — es tabla precisamente porque la lista aún no está cerrada (EP2-04, decisión 1.2 de E3).
- No agregues un campo de texto libre para marca/modelo "por si acaso": el combobox de Lovable (EP2-03) depende de que sean tablas normalizadas, no texto.
- No dejes `armor_levels` sin poblar esperando la confirmación del cliente — bloquea probar todo lo demás. Precarga la propuesta y anota el pendiente.

## Criterio de terminado

- Las 5 tablas existen con sus índices e RLS activa.
- Las categorías de AFYSA están precargadas en el orden correcto.
- La prueba de `tenant_is_live` con el tenant en borrador vs. activo se ejecutó y el resultado quedó documentado.
- El pendiente de "lista final de niveles de blindaje, a confirmar con AFYSA" está anotado explícitamente en el resumen entregado al usuario.
