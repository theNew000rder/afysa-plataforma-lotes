# Supabase 10 · Verificación final del esquema

**Herramienta:** Claude Code + Supabase MCP
**Historias:** transversal — es la puerta de salida de E3 antes de construir sobre el schema en Lovable.
**Depende de:** `supabase/01` a `supabase/09` completos.
**Bloquea:** `lovable/01`. No sigas a Lovable sin pasar este prompt.

Este prompt no agrega nada nuevo: ejecuta literalmente los 10 puntos de verificación de `E3-esquema-base-de-datos.md` §9, que el propio documento marca como condición para "dar el schema por bueno".

---

## Contexto para pegar en Claude Code

```
Adjunto E3-esquema-base-de-datos.md, sección 9 completa ("Verificación
mínima antes de dar el schema por bueno"). El proyecto Supabase de
AFYSA ya tiene todas las migraciones de supabase/01 a supabase/09
aplicadas. Antes de conectar Lovable, corre las 10 verificaciones tal
cual están escritas y repórtalas una por una con su resultado real.
```

## Prompt

```
Usando el Supabase MCP, ejecuta y reporta el resultado exacto (no
"debería pasar": el resultado real de la consulta) de cada punto:

1. DELETE FROM vehicles WHERE id = (cualquier fila de prueba) → debe
   fallar con el mensaje del trigger block_vehicle_delete.
2. Como rol anon, SELECT vin FROM vehicles → debe fallar por permiso de
   columna (no por RLS, por GRANT).
3. Como rol anon, SELECT * FROM leads → cero filas, incluso si insertas
   uno de prueba primero vía submit_lead().
4. Con el tenant AFYSA en status = 'suspendido' (cámbialo temporalmente
   y regrésalo a 'activo' al terminar), cualquier lectura pública sobre
   vehicles/categories/brands/services → cero filas.
5. Cambia el status de un vehículo de prueba a 'vendido' → confirma
   is_published = false, is_featured = false, sold_at con valor, y una
   fila nueva en vehicle_status_history.
6. Inserta un ai_credit_usage con kind='usage' y delta mayor (en valor
   absoluto) al saldo actual del tenant → debe fallar con "Créditos
   insuficientes para esta operación".
7. Llama track_event('page_view', ...) dos veces con el mismo
   session_id y vehicle_id dentro de 30 minutos → un solo registro en
   lead_events.
8. Llama submit_lead sin p_phone ni p_email → debe fallar por la
   constraint leads_contact_rule.
9. Intenta marcar un vehículo is_armored = true con armor_level_id NULL
   → debe fallar por vehicles_armor_rule.
10. Con un segundo tenant de prueba (créalo si no existe uno), un admin
    del tenant A consultando cualquier tabla de negocio → cero filas
    del tenant B, en TODAS las tablas con RLS, no solo en vehicles.

Si CUALQUIERA de los puntos 2, 3 o 10 falla, detente y repórtalo como
bloqueante antes de tocar nada más — E3-esquema-base-de-datos.md es
explícito en que esos tres son los que no se pueden posponer.
```

## Qué NO hacer

- No marques una verificación como "pasada" sin haber ejecutado la consulta real contra el proyecto — este prompt existe precisamente para no confiar en la lectura del SQL, sino en el comportamiento observado.
- No dejes el segundo tenant de prueba del punto 10 creado en el proyecto de producción de AFYSA sin limpiarlo después (o táchalo claramente como "tenant de prueba, no eliminar hasta confirmar aislamiento en fase B").
- No avances a `lovable/01` si el punto 2, 3 o 10 falló — corrige primero.

## Criterio de terminado

- Los 10 puntos tienen un resultado documentado, con el output real de la consulta (no una suposición).
- Si algo falló, hay una corrección aplicada y una re-verificación de ese punto específico.
- Ningún dato de prueba usado en esta verificación (tenant B, vehículo de prueba, lead de prueba) queda mezclado con datos reales de AFYSA sin marcar.
