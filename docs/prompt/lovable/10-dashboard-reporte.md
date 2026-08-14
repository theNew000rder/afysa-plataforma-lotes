# Lovable 10 · Dashboard y reporte del mes 1

**Herramienta:** Lovable (chat)
**Historias:** EP4-08 (aviso de lead nuevo — la parte de configuración en Ajustes), EP4-09 (dashboard), EP4-10 (reporte del mes 1)
**Depende de:** `lovable/09` (eventos y leads ya se generan), `supabase/08` (vistas `v_vehicle_metrics`, `v_inventory_freshness`, `v_publish_time`), `supabase/09` (Edge Function `notify-new-lead`).
**Bloquea:** nada técnicamente — es el final de la Épica 4, la última que puede construirse antes de la Épica 5 (AI) según el Documento Maestro.

Léelo junto con C3/S8 de `00-CONTRADICCIONES-Y-SUPUESTOS.md` antes de construir una sola tarjeta: **las tres métricas (vistas, intenciones, leads) van siempre separadas, nunca sumadas.**

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-4-leads-crm.md (EP4-08 a EP4-10) y
E2-prediseno-interfaz.md (A1) + 00-CONTRADICCIONES-Y-SUPUESTOS.md (C3,
S8, y el riesgo al pie de la Épica 4). Este dashboard es el argumento
de renovación de la mensualidad (R3): si mezcla clics de WhatsApp con
leads reales, el número de este mes no será comparable con el del
siguiente y pierde el argumento.
```

## Prompt

```
**Configuración del aviso de lead nuevo (EP4-08)**, en la pestaña
Contacto de Ajustes (lovable/02):
- Activado/desactivado y lista de destinatarios — mapea directo a
  `site_settings.contact_emails` y al flag que agregaste (o vas a
  agregar) en `supabase/09` para habilitar/deshabilitar el envío.
- Deja claro en la UI que el envío por WhatsApp no existe en MVP
  (requiere WhatsApp Business API, fuera de alcance — D5) y que si el
  correo falla, el lead de todos modos queda guardado (el registro en
  BD es la fuente de verdad, nunca el correo).

**Dashboard (EP4-09, A1)**:
Fila 1, cuatro tarjetas con comparativo contra el mes anterior:
- Leads del mes (con datos de contacto — form_submit + service_request,
  de `v_vehicle_metrics` agregado o de una consulta directa a `leads`).
- Intenciones de contacto (whatsapp_click + phone_click), ETIQUETADAS
  explícitamente como "intenciones", nunca mostradas junto a "leads"
  sin esa distinción visual.
- Vistas de fichas (page_view).
- Frescura del inventario: % revisado en 7 días — lee directo de
  `v_inventory_freshness`, no lo recalcules en el cliente (es el KPI 2).

Fila 2:
- Vehículos más vistos: top 10 con vistas, intenciones y leads por
  unidad, de `v_vehicle_metrics`.
- Leads recientes: últimos 5 con acceso directo al detalle.

Fila 3:
- Gráfica de leads y vistas por día del mes (dos series separadas, no
  apiladas en una sola si eso implica sumarlas).
- Tiempo promedio de publicación (KPI 1, de `v_publish_time`) y saldo
  de créditos (de `tenants.ai_credit_balance`).

Selector de rango de fechas arriba a la derecha. Estado vacío del mes 1
(sin datos): en vez de mostrar ceros sin contexto, un texto que explique
que la medición empieza al publicar la primera unidad, con lo que se
verá ahí una vez haya datos.

**Reporte del mes 1 (EP4-10)**:
- Exportación en PDF con el resumen (mismas métricas del dashboard,
  para el rango de fechas elegido) y en CSV con el detalle de leads.
- Incluye baseline del primer mes y una nota EXPLÍCITA en el PDF: "El
  KPI 3 mide, no compromete meta" (§10 del Documento Maestro) — no la
  omitas, es la que evita que el reporte se lea como una promesa de
  resultados.
- El PDF lleva el logo del tenant (site_settings.logo_light_url o
  logo_dark_url según el fondo del documento) y el periodo cubierto.
```

## Qué NO hacer

- No sumes "intenciones de contacto" y "leads" en una sola cifra de "interés total" en ninguna tarjeta, gráfica o exportación — es la contradicción C3/S8 que el proyecto ya resolvió; una tarjeta que las mezcla revive el problema de raíz.
- No calcules el KPI 1 o el KPI 2 con una consulta propia en el cliente "para tener más control del formato" — usa las vistas `v_publish_time` y `v_inventory_freshness` tal cual, son la fuente de verdad versionada del backend.
- No presentes el reporte del mes 1 como si comprometiera una meta de ventas o de leads — el propio Documento Maestro exige la nota explícita de que el KPI 3 solo mide, no compromete, precisamente para evitar esa lectura.
- No dejes las tarjetas del mes 1 en cero sin explicación — un dashboard vacío sin contexto se lee como "esto no funciona", cuando en realidad es que aún no hay tráfico.

## Criterio de terminado

- El dashboard muestra las tres métricas (vistas, intenciones, leads) siempre separadas y etiquetadas, con datos reales del rango de fechas seleccionado.
- KPI 1 y KPI 2 en el dashboard coinciden exactamente con lo que devuelven `v_publish_time` y `v_inventory_freshness`.
- El reporte en PDF y CSV se generó al menos una vez con datos de prueba, incluye la nota sobre el KPI 3, y lleva el logo del tenant.
- El aviso de lead nuevo está configurable desde Ajustes y su comportamiento ante fallo de envío es el esperado (el lead no se pierde).
