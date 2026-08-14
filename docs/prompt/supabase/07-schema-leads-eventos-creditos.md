# Supabase 07 · Leads, eventos de tracking y créditos AI

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP1-11 (saldo de créditos visible), EP4-01 (registrar vistas), EP4-02/EP4-03 (contacto WhatsApp/teléfono, vía `track_event`), EP4-04 (formulario de contacto, vía `submit_lead`), EP4-05 (formulario de blindaje), EP4-06/EP4-07 (tabla y estado de leads, vía RLS admin), EP4-11 (protección contra escritura anónima abusiva), EP5-08 (débito de créditos)
**Depende de:** `supabase/04` (vehicles), `supabase/06` (services).
**Bloquea:** `lovable/09` (tracking y leads), `lovable/10` (dashboard), `supabase/09` (Edge Function de aviso de lead).

Esta es la migración que sostiene R3 (el argumento de renovación) y mitiga R4 (escritura anónima abusiva). Léela junto con `00-CONTRADICCIONES-Y-SUPUESTOS.md` (C3/S8: leads ≠ intenciones).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (secciones 8, 9, 10.4, 11.7, 11.8, 12, 13) y
E1-epica-4-leads-crm.md completo. La regla que gobierna todo este
prompt: los anónimos escriben leads y eventos, pero NUNCA los leen —
ni siquiera el que acaban de insertar. Toda la escritura anónima pasa
por dos funciones RPC (submit_lead, track_event), nunca por INSERT
directo a la tabla.
```

## Prompt

```
Usando el Supabase MCP, en una nueva migración:

1. Crea `leads` con su constraint leads_contact_rule (un lead sin
   teléfono NI correo no es un lead, es la definición de S8) y sus 3
   índices.
2. Crea `lead_notes` (notas acumulativas, nunca se sobrescriben — D11 /
   EP4-07) y su índice.
3. Crea `lead_events` con event_type restringido a los 5 valores
   exactos del §9 (page_view, whatsapp_click, phone_click, form_submit,
   service_request) y sus 3 índices, incluido
   lead_events_dedupe_idx — es el índice del que depende que la
   deduplicación de page_view no degrade el sitio bajo tráfico real
   (comentario explícito en E3-schema.sql, no lo omitas).
4. Crea `ai_credit_usage` con su constraint ai_credit_sign_rule (usage
   siempre negativo, grant/refund siempre positivos) y su índice.
5. Crea el trigger `apply_credit_delta` (sección 10.4): mantiene
   tenants.ai_credit_balance como caché consistente del libro mayor, y
   lanza excepción si el saldo resultante sería negativo. Este trigger
   es EP5-08 en la base de datos: "saldo insuficiente bloquea la
   operación, no se ejecuta a medias".
6. Habilita RLS y crea las políticas de las secciones 11.7 y 11.8:
   leads_admin, lead_notes_admin, lead_events_admin (solo SELECT: nadie
   edita ni borra eventos), leads_anon_insert (estado forzado a
   'nuevo'), lead_events_anon_insert, credits_read, credits_usage_insert
   (el admin solo registra 'usage'; otorgar crédito es exclusivo del
   operador — revisa que la policy lo aplique con el OR de
   is_platform_operator() tal cual está en E3-schema.sql).
7. Aplica los REVOKE/GRANT de columna de la sección 12 sobre `leads` y
   `lead_events`: el rol anon solo tiene INSERT de columnas específicas,
   nunca SELECT.
8. Crea las dos funciones RPC de la sección 13, `track_event` y
   `submit_lead`, tal cual — nota los detalles que son la mitigación
   real de R4 y de EP4-11:
   - `track_event` rechaza cualquier event_type que no sea page_view/
     whatsapp_click/phone_click (form_submit y service_request SOLO se
     generan desde submit_lead, nunca directo).
   - `track_event` deduplica page_view por session_id + vehicle_id en
     ventana de 30 minutos ANTES de insertar.
   - `submit_lead` implementa el honeypot: si p_honeypot trae cualquier
     valor no vacío, retorna en silencio sin insertar nada (nunca un
     error que le confirme al bot que fue detectado).
   - `submit_lead` exige p_consent = true o lanza excepción (LFPDPPP,
     S6).
   - `submit_lead` inserta el lead Y el lead_event correspondiente
     (form_submit o service_request según el source) en la misma
     transacción.
9. Revoca el EXECUTE público de ambas funciones y otórgalo solo a anon
   y authenticated, como en E3-schema.sql.
10. Pruebas de aceptación obligatorias, repórtalas una por una:
    a. Como anónimo, SELECT * FROM leads → cero filas, incluso justo
       después de insertar uno propio vía submit_lead.
    b. Llamar track_event('page_view', mismo vehículo, misma sesión)
       dos veces seguidas → un solo registro en lead_events.
    c. Insertar un ai_credit_usage de tipo 'usage' con delta mayor al
       saldo actual del tenant → debe fallar con "Créditos
       insuficientes".
    d. Llamar submit_lead con p_honeypot = 'cualquier-cosa' → no debe
       insertar nada ni en leads ni en lead_events, y no debe lanzar
       error.
```

## Qué NO hacer

- No le des a `anon` una política de `SELECT` sobre `leads` o `lead_events` "para que el sitio pueda confirmar la inserción" — el diseño asume que el frontend confía en el resultado de la función RPC (void), no en releer la fila. Si Lovable necesita mostrar una confirmación, que la muestre con el propio estado del formulario, no con una relectura de la base.
- No fusiones `submit_lead` y `track_event` en una sola función "para simplificar" — `track_event` es de uso libre y sin consentimiento explícito por evento (son clics, no datos personales estructurados), mientras que `submit_lead` exige consentimiento porque captura datos de contacto (S6). Mezclarlas complica la trazabilidad legal.
- No pongas el rate limit por IP dentro de esta migración — el esquema explícitamente no lo resuelve (§8 de `E3-esquema-base-de-datos.md`, punto 1): eso vive en la capa de borde, ver `claude-code/03-rate-limiting-antispam-borde.md`.

## Criterio de terminado

- Las 4 tablas, el trigger de créditos y las 2 funciones RPC existen y coinciden con `E3-schema.sql`.
- Las 4 pruebas de aceptación del punto 10 pasaron y están documentadas con su resultado real.
- El rate limiting por IP quedó explícitamente marcado como pendiente de la capa de borde, no como "ya resuelto aquí".
