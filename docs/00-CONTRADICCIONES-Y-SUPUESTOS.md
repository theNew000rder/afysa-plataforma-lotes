# 00 · Contradicciones detectadas y supuestos nuevos
**Versión 1.0 · 11 de agosto de 2026**
**Transversal a E1, E2 y E3 · Documento Maestro v3 · Piloto AFYSA**

El Prompt Maestro (§14) obliga a señalar contradicciones reales **antes** de producir. Estas son. Cada entregable posterior asume el *default propuesto*; si rechazas alguno, indica cuál y qué entregables hay que rehacer.

---

## Contradicciones

### C1 — `consignación` no es un estado de disponibilidad
**Dónde:** §7 lista el estado como `disponible / apartado / vendido / consignación`. El prompt de E3 (§15) ordena que la lectura pública sea "solo de vehículos publicados disponibles/apartados".

**Por qué es contradicción:** un vehículo en consignación es un vehículo **a la venta**. Con la regla de E3 quedaría invisible en el sitio público — el lote perdería inventario vendible sin darse cuenta. La causa raíz es que se están mezclando dos ejes independientes: *disponibilidad comercial* (¿se puede comprar hoy?) y *régimen de propiedad* (¿es del lote o de un tercero?).

**Default propuesto:**
- `status` ∈ (`disponible`, `apartado`, `vendido`) — controla visibilidad pública.
- `is_consignment BOOLEAN` — dato interno, nunca público, filtrable en el admin.

**Impacto si se rechaza:** cambia el `CHECK` del enum en E3, la política RLS de lectura pública y el selector de estado en E2.

---

### C2 — El KPI 2 no es medible con el modelo de datos del §7
**Dónde:** §10 KPI 2: "≥ 90% de unidades publicadas revisadas en los últimos 7 días". El §7 no define ningún campo ni acción de "revisión".

**Por qué es contradicción:** "revisada" no equivale a "editada" — un vehículo cuyo precio sigue vigente no se edita, pero sí se revisa. Sin una acción explícita, el KPI se mide con `updated_at`, que premia el ruido (cualquier cambio menor cuenta) y castiga el inventario correcto.

**Default propuesto:** columna `reviewed_at` + acción "Marcar revisado" en el admin (individual y masiva) + indicador de frescura en el dashboard. Es la historia EP2-12.

---

### C3 — "Leads del mes" no está definido y el KPI 3 no será comparable
**Dónde:** §9 mete en la misma bolsa eventos con datos de contacto (`form_submit`, `service_request`) y eventos sin ellos (`whatsapp_click`, `phone_click`), y luego pide un dashboard de "leads del mes" que es el argumento de renovación (R3).

**Por qué es contradicción:** un clic a WhatsApp no es un lead — es una intención. Si el número del mes 1 mezcla ambos y el mes 2 cambia la proporción, el reporte de renovación no significa nada. Peor: el clic a WhatsApp es el evento más frecuente y el que **no** puedes atribuir a un cierre, porque la conversación ocurre fuera de la plataforma.

**Default propuesto:** tres métricas separadas, siempre juntas en el reporte:
1. **Leads** — registros con datos de contacto capturados en la plataforma (`form_submit`, `service_request`). Entran al mini-CRM.
2. **Intenciones de contacto** — `whatsapp_click` + `phone_click`. No entran al CRM.
3. **Vistas** — `page_view`.

Y una tasa derivada: vistas → intención → lead.

---

### C4 — Ruta de login "no obvia" excluida en `robots.txt` se autodelata
**Dónde:** D4 pide login en ruta no obvia; §5/E4 piden sitemap y control de indexación.

**Por qué es contradicción:** `robots.txt` es público. Poner `Disallow: /panel-afysa-2026` publica exactamente lo que se quería esconder, y es lo primero que revisa un escáner automatizado.

**Default propuesto:** la ruta de login **no se menciona en `robots.txt`**. Se controla con `<meta name="robots" content="noindex,nofollow">` en el head y con exclusión del sitemap. Además: rate limit de intentos fallidos, porque "no obvia" no es un control de seguridad — es solo reducción de ruido.

---

### C5 — D9 ("el admin nunca edita diseño") vs. logo del lote
**Dónde:** D9 y §6 prohíben controles de diseño en el admin. §8 exige "logo del lote" en el slideshow, y todo sitio necesita logo y favicon.

**Por qué es contradicción:** el logo es un archivo que el cliente debe poder reemplazar sin llamarnos, pero cae del lado visual de la frontera.

**Default propuesto:** excepción explícita y acotada. El admin puede subir **logo (claro y oscuro) y favicon**, nada más. Colores, tipografía, espaciado y layout siguen en código (D9 intacto). Se documenta como "identidad", no como "diseño".

---

## Supuestos nuevos (continúan la numeración del §3)

| # | Supuesto | Default asumido | Bloquea |
|---|----------|-----------------|---------|
| **S7** | Consignación (C1) | Eje separado: `status` + `is_consignment` interno | No |
| **S8** | Definición de lead (C3) | Lead = evento con datos de contacto; clics = intenciones | No, pero define el reporte del mes 1 |
| **S9** | Reposición de créditos en fotos AI rechazadas | Se repone el crédito cuando el rechazo es por alteración del vehículo (extiende D7 de video a foto). El rechazo por gusto estético no repone. | No |
| **S10** | Logo y favicon (C5) | Subibles desde el admin | No |
| **S11** | Cookies y analítica | Tracking propio con `sessionStorage` + eventos en BD, sin cookies de terceros → **no se requiere banner de cookies** (resuelve S6 a favor de "sin banner"). Si se instala Google Analytics, el banner vuelve a ser obligatorio. | No |
| **S12** | Estructura de URL de ficha | Plana: `/vehiculos/{slug}`. No `/categoria/{slug}`, para que un cambio de categoría no rompa la URL ni obligue a un 301. | No |
| **S13** | Marca y modelo | Catálogo normalizado (tablas `brands`/`models`), no texto libre. Sin esto el filtro D15 se ensucia al tercer vehículo ("BMW", "Bmw", "B.M.W."). | No |
| **S14** | Slug de vehículo | Se genera al crear y **no cambia** al editar. Si se fuerza un cambio, el slug anterior se conserva y responde 301. | No |
| **S15** | Duración del slideshow | 20–30 s, salidas 16:9 (sitio) y 9:16 (redes) | No |

---

## Riesgo nuevo (no estaba en §12)

**R4 — La tabla de eventos es escribible por anónimos.** `lead_events` y `leads` reciben escrituras sin autenticación (es la única forma de medir tráfico anónimo). Sin control, cualquiera puede inflar `page_view` — y el dashboard de vistas es el argumento de renovación (R3), es decir, el dato que más conviene falsear y el más fácil de falsear.

**Mitigación mínima en MVP:** honeypot en formularios, rate limit por IP en la capa de borde, deduplicación de `page_view` por sesión en ventana de 30 minutos, límite de longitud por campo, y `CHECK` de `event_type` contra lista cerrada. Ninguna de estas es a prueba de un atacante decidido; son suficientes contra bots genéricos, que es el escenario real de un lote de autos.
