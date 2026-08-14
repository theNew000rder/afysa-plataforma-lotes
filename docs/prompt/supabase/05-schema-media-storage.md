# Supabase 05 · Media y Storage (fotos, video, originales)

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP2-07 (galería ordenable), EP2-13 (video del vehículo), EP5-04 (originales siempre conservados y reversibles)
**Depende de:** `supabase/04` (media.vehicle_id referencia vehicles).
**Bloquea:** `lovable/04` (subida de fotos), `supabase/09` (Edge Function de procesamiento AI lee/escribe estas rutas).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (sección 6) y E1-epica-2-inventario.md +
E1-epica-5-ai.md (en especial EP5-04: los originales nunca se
sobrescriben). Vamos a crear la tabla media y los buckets de Supabase
Storage que la respaldan, con la separación original/procesada que
protege el material real del cliente.
```

## Prompt

```
Usando el Supabase MCP:

1. Crea la tabla `media` exactamente como en la sección 6 de
   E3-schema.sql: kind (image/video), original_path, processed_path,
   display_path, ai_status (none/processing/pending_review/approved/
   rejected), ai_operations, ai_reject_reason, alt_text, position,
   dimensiones, deleted_at (papelera de 30 días, EP2-07), y los índices
   media_vehicle_pos_idx (parcial: no borradas) y
   media_review_queue_idx (parcial: pendientes de revisión).
2. Habilita RLS y crea media_admin y media_public (sección 11.5): el
   público solo ve fotos con deleted_at nulo de vehículos que ya pasan
   el filtro público de vehicles_public.
3. Crea dos buckets de Storage:
   - `vehicle-media-originals`: PRIVADO. Solo el rol autenticado del
     tenant dueño puede leer/escribir (política de Storage basada en el
     tenant_id embebido en la ruta del objeto, ej.
     `{tenant_id}/{vehicle_id}/original/{filename}`). Nadie más lo lee,
     ni siquiera con el vehículo publicado — el original no es lo que
     se muestra al público (EP5-04).
   - `vehicle-media-public`: PÚBLICO de lectura (las variantes WEBP
     responsivas que sí se publican), escritura restringida al admin
     del tenant dueño. Ruta sugerida:
     `{tenant_id}/{vehicle_id}/display/{filename}`.
4. Define las políticas de Storage (a nivel de bucket, con
   `storage.objects`) usando el mismo patrón de tenant_id que el resto
   del esquema: un admin autenticado solo puede subir/leer/borrar
   dentro de la carpeta de su propio tenant_id (compara el primer
   segmento de la ruta contra current_tenant_id()).
5. Documenta en tu resumen: el original SIEMPRE se sube primero al
   bucket privado; `display_path` empieza apuntando al original (no hay
   "procesada" todavía); "Volver al original" (EP5-04) es
   `update media set display_path = original_path where id = ...` y no
   cuesta créditos porque no llama a ningún proveedor externo.
6. Prueba de aceptación: como usuario anónimo, intenta leer un objeto
   del bucket `vehicle-media-originals` por URL directa → debe fallar.
   Como anónimo, lee un objeto de `vehicle-media-public` de un vehículo
   publicado → debe funcionar. Reporta ambos resultados.
```

## Qué NO hacer

- No uses un solo bucket para originales y procesadas "para simplificar" — la separación de bucket (no solo de columna) es la que hace verificable que el original nunca es servido al público por accidente.
- No hagas público el bucket de originales aunque sea "más simple para depurar" — un original filtrado de un vehículo blindado premium es exactamente el riesgo legal que describe el §8 del Documento Maestro.
- No implementes borrado físico inmediato al eliminar una foto desde el admin: EP2-07 pide papelera de 30 días (`media.deleted_at`), no un DELETE de Storage al instante.

## Criterio de terminado

- La tabla `media` y sus dos políticas RLS existen.
- Los dos buckets existen con las políticas de Storage correctas, y la prueba de acceso anónimo del punto 6 pasó con el resultado esperado en ambos casos.
- El comportamiento de "volver al original" está documentado y no requiere ninguna llamada a un proveedor externo ni descuenta créditos.
