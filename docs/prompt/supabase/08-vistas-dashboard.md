# Supabase 08 · Vistas de apoyo al dashboard (KPIs)

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP2-12 (control de frescura — es el KPI 2), EP4-09 (dashboard), EP4-10 (reporte del mes 1)
**Depende de:** `supabase/04` (vehicles), `supabase/07` (lead_events).
**Bloquea:** `lovable/05` (indicadores de frescura en el admin), `lovable/10` (dashboard y reporte).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (sección 14) y E1-epica-2-inventario.md (EP2-12)
+ E1-epica-4-leads-crm.md (EP4-09, EP4-10), en especial C2 y C3/S8 de
00-CONTRADICCIONES-Y-SUPUESTOS.md. Las tres métricas del dashboard
(vistas, intenciones, leads) deben quedar separadas por diseño: nunca
sumadas en una sola cifra.
```

## Prompt

```
Usando el Supabase MCP, crea las 3 vistas de la sección 14 de
E3-schema.sql, TODAS con `with (security_invoker = true)` — sin esa
opción, una vista se convierte en una fuga entre tenants porque
heredaría los permisos de quien la creó (probablemente tú, con
privilegios de superusuario) en vez de los del que consulta:

1. `v_vehicle_metrics`: por vehículo, cuenta por separado views
   (page_view), contact_intents (whatsapp_click + phone_click) y leads
   (form_submit + service_request), más last_event_at. Es la base de
   "vehículos más vistos" y "vehículos con más leads" de EP4-09.
2. `v_inventory_freshness`: por tenant, published, reviewed_7d (
   reviewed_at en los últimos 7 días) y freshness_pct redondeado a 1
   decimal, filtrando solo vehículos publicados y en estado disponible
   o apartado. Este número, tal cual, ES el KPI 2 — no un cálculo
   aproximado del dashboard, la fuente de verdad vive aquí.
3. `v_publish_time`: por tenant, avg_time_to_publish (published_at
   menos draft_started_at) y sample (cuántos vehículos entran en el
   promedio). Este número ES el KPI 1.

Después de crearlas:
- Confirma con \d+ o el equivalente del MCP que las tres tienen
  security_invoker = true.
- Prueba v_inventory_freshness y v_publish_time contra el tenant AFYSA
  con los datos de prueba que existan hasta ahora (aunque sean pocos o
  cero filas) y reporta el resultado — si aún no hay vehículos
  publicados, freshness_pct y avg_time_to_publish deben comportarse sin
  errores (división por cero manejada con nullif, ya está en el SQL:
  verifica que no truene).
- Prueba que un admin del tenant A, consultando estas vistas, nunca ve
  filas del tenant B (si ya existe un segundo tenant de prueba; si no,
  documenta la prueba como pendiente para cuando exista).
```

## Qué NO hacer

- No calcules estas tres métricas en el frontend a partir de un SELECT crudo sobre `lead_events` y `vehicles` "para tener más flexibilidad" — el objetivo de tener vistas es que el KPI 1 y el KPI 2 tengan una única definición versionada en la base, no una reinterpretada cada vez que alguien escribe el dashboard.
- No mezcles `contact_intents` y `leads` en una sola columna "total de interés" — es exactamente la contradicción C3/S8 que ya se resolvió; no la reintroduzcas en la capa de vistas.
- No olvides `security_invoker = true` en ninguna de las tres — es fácil de omitir y el error no se nota hasta que hay un segundo tenant.

## Criterio de terminado

- Las 3 vistas existen, con `security_invoker = true` confirmado.
- Cada una fue probada contra el tenant AFYSA y el resultado (aunque sea con datos mínimos) está documentado.
- Si existe un segundo tenant de prueba, la prueba de aislamiento entre tenants pasó; si no, quedó anotada como pendiente explícito.
