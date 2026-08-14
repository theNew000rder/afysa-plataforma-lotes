# Supabase 09 · Edge Functions (aviso de lead, webhooks, pipeline AI)

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP4-08 (aviso de lead nuevo), EP1-09/EP3-08 (invalidación de caché de pre-rendering al publicar/despublicar — lado Supabase del webhook), EP5-01/EP5-02/EP5-03 (mejora, fondo, difuminado — orquestación del proveedor externo), EP5-09 (procesamiento por lote), EP5-10 (falla del proveedor), EP5-06 (video slideshow)
**Depende de:** `supabase/04` (vehicles), `supabase/05` (media), `supabase/07` (leads, ai_credit_usage).
**Bloquea:** `lovable/11` (UI de pipeline AI llama a estas funciones), `claude-code/04` (el webhook de invalidación de caché recibe lo que estas funciones disparan).

Esta es la única pieza de "backend con lógica de aplicación" del proyecto — todo lo demás es SQL declarativo. Vive en Supabase (Edge Functions, Deno) y no en un servidor aparte, porque el Supabase MCP la despliega y versiona igual que las migraciones.

---

## Contexto para pegar en Claude Code

```
Adjunto E1-epica-4-leads-crm.md (EP4-08), E1-epica-5-ai.md completo, y
E3-esquema-base-de-datos.md §8 ("lo que el esquema NO resuelve").
Vamos a crear 3 Edge Functions en el proyecto Supabase de AFYSA. El
proveedor de procesamiento de fotos AI sigue pendiente de selección
(EP5-11): construye la función con una interfaz de proveedor
intercambiable, no acoplada a un proveedor específico.
```

## Prompt

```
Usando el Supabase MCP, crea y despliega 3 Edge Functions:

1. `notify-new-lead` (EP4-08)
   - Se dispara con un Database Webhook en INSERT sobre `leads`.
   - Lee site_settings.contact_emails del tenant del lead. Si la lista
     está vacía o el aviso está desactivado (agrega una columna
     `leads_notify_enabled boolean default true` a site_settings si no
     existe todavía — dilo explícitamente si tienes que alterar el
     schema de un prompt anterior), no hace nada.
   - Envía un correo (usa el proveedor de correo transaccional que ya
     esté disponible en el plan de Supabase, o Resend/Postmark vía API
     si se necesita una clave nueva — pregúntame antes de dar de alta
     una cuenta en un servicio externo nuevo) con nombre, teléfono,
     vehículo (si aplica) y enlace directo al lead en el admin.
   - Si el envío falla, el error se registra en los logs de la función
     pero NUNCA revierte ni afecta el INSERT en `leads` — el registro
     en base de datos es la fuente de verdad, el correo es best-effort
     (criterio explícito de EP4-08).

2. `invalidate-prerender-cache` (soporte de EP1-09/EP3-07/EP3-08)
   - Se dispara con un Database Webhook en UPDATE sobre `vehicles`
     cuando `is_published` o `status` cambian, y en cualquier cambio
     sobre `categories.is_visible` o `services.is_active`.
   - Hace una petición HTTP autenticada al endpoint de purga de la capa
     de pre-rendering (ese endpoint lo expone `claude-code/02` — aquí
     solo defines el payload: tenant_id, tipo de recurso, slug/URL
     afectada). Si el endpoint aún no existe, deja la función lista
     pero documenta que fallará hasta que `claude-code/02` y
     `claude-code/04` estén desplegados — no inventes una URL de
     ejemplo que parezca real.
   - Debe disparar también la regeneración de `sitemap.xml` (EP3-07):
     decide si el sitemap se genera en esta misma función (una vista o
     función SQL que arme el XML) o si la capa de pre-rendering lo
     genera al recibir la purga; documenta la decisión que tomes.

3. `process-vehicle-photo` (EP5-01, EP5-02, EP5-03, EP5-09, EP5-10)
   - Recibe media_id (o una lista para EP5-09, procesamiento por lote)
     y las operaciones a aplicar (enhance, background, plate_blur —
     coinciden con `media.ai_operations`).
   - ANTES de llamar al proveedor externo, calcula el costo en créditos
     de la operación y llama a la lógica de débito (inserta en
     ai_credit_usage con kind='usage'; el trigger apply_credit_delta de
     supabase/07 rechaza la operación si el saldo no alcanza — deja que
     el trigger sea el que bloquee, no dupliques la validación aquí de
     forma distinta).
   - Marca `media.ai_status = 'processing'` antes de llamar al
     proveedor, y `pending_review` al recibir el resultado (EP5-01,
     EP5-05: nada llega a publicado sin revisión humana).
   - Si el proveedor falla o hace timeout (define un timeout explícito,
     no lo dejes indefinido — EP5-10): NO se cobra el crédito (revierte
     el `usage` con un `refund` del mismo monto y motivo
     'provider_error', nunca "ajusta" el saldo directamente), se marca
     `media.ai_status = 'none'` de vuelta, y se registra el error para
     poder reclamar al proveedor.
   - El proveedor real queda pendiente de EP5-11 (selección en E4).
     Implementa esta función contra una interfaz `PhotoProvider` (o
     equivalente) con un adaptador de prueba/mock, para que cambiar de
     proveedor después sea configuración, no reescritura.

Al terminar, reporta: qué credenciales o cuentas de terceros faltan
para que `notify-new-lead` (correo) y `process-vehicle-photo`
(proveedor AI) funcionen en producción, porque ninguna de las dos
puede probarse de extremo a extremo sin ellas.
```

## Qué NO hacer

- No debites créditos "directamente" actualizando `tenants.ai_credit_balance` desde la función — todo movimiento de crédito pasa por un INSERT en `ai_credit_usage` para que el libro mayor (D10, EP5-08) sea siempre la fuente de verdad, nunca un ajuste silencioso.
- No acoples `process-vehicle-photo` a un proveedor de AI específico todavía — EP5-11 dice explícitamente que la selección de proveedor es una decisión pendiente de E4, y construir contra una interfaz intercambiable es más barato ahora que migrar después.
- No dejes que un correo fallido de `notify-new-lead` bloquee o revierta la inserción del lead — es la garantía explícita de EP4-08 de que el lead nunca se pierde.

## Criterio de terminado

- Las 3 funciones están desplegadas en el proyecto Supabase.
- `notify-new-lead` se probó con un lead de prueba (aunque el envío de correo real quede pendiente de credenciales, la lógica de selección de destinatarios y el comportamiento ante fallo están verificados).
- `process-vehicle-photo` maneja el ciclo completo débito → llamada al proveedor (mock) → estado `pending_review`, y el camino de falla (reembolso + `ai_status` de vuelta a `none`) fue probado con el adaptador de prueba.
- Quedó una lista explícita de credenciales/cuentas externas pendientes para producción.
