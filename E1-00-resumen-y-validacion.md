# E1 · Resumen, orden de construcción y validación
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**

Archivos de E1:
`00-CONTRADICCIONES-Y-SUPUESTOS.md` · `E1-epica-1-plataforma-base.md` · `E1-epica-2-inventario.md` · `E1-epica-3-sitio-publico-seo.md` · `E1-epica-4-leads-crm.md` · `E1-epica-5-ai.md`

---

## Conteo por prioridad

| Épica | MVP-crítico | MVP | Post-piloto / fuera | Total |
|---|---|---|---|---|
| 1 · Plataforma y base | 5 | 7 | 1 | 13 |
| 2 · Inventario | 7 | 7 | 1 | 15 |
| 3 · Sitio público y SEO | 9 | 7 | 1 | 17 |
| 4 · Leads y mini-CRM | 6 | 5 | 2 | 13 |
| 5 · AI | 4 | 5 | 2 | 11 |
| **Total** | **31** | **31** | **7** | **69** |

Las 31 historias MVP-crítico son el mínimo para lanzar AFYSA. Las 31 MVP son necesarias para cobrar la mensualidad con argumento (R3). Las 7 restantes están fuera del piloto por decisión, no por falta de tiempo.

---

## Orden de construcción

Respeta §13 ("Inventario + Sitio público primero y completos; AI al final") y agrega el desglose:

1. **Base** — EP1-01, 03, 04, 06 (tenant, cuentas, login, ajustes). Sin esto nada existe.
2. **Inventario** — Épica 2 completa hasta EP2-13.
3. **Sitio público** — Épica 3 completa. Aquí se decide R1.
4. **Leads y medición** — Épica 4 completa. Sin esto la mensualidad no se defiende.
5. **AI** — Épica 5, con fotos reales de AFYSA.
6. **Cierre** — EP1-09 (dominio y pre-rendering en producción), EP1-10, EP1-12, EP3-16.

**Adelanto obligatorio:** EP1-09 y EP3-10 (pre-rendering) deben probarse en cuanto existan 3 fichas reales, no al final. Ver el riesgo al pie de la Épica 3.

---

## Ruta crítica

```
EP1-01 → EP1-03 → EP1-04 → EP2-01 → EP2-03 → EP2-02 → EP2-06/07
       → EP3-04 → EP3-03 → EP3-05/06 → EP3-07 → EP3-10 → EP3-16 (KPI 4)
       → EP4-01/02/04 → EP4-09 (argumento de renovación)
```

Todo lo demás puede paralelizarse o retrasarse. Las dos historias cuyo retraso mueve la fecha de lanzamiento son **EP3-10** (pre-rendering) y **EP2-02** (alta de vehículo).

---

## Cobertura de decisiones cerradas

| Decisión | Dónde se implementa |
|---|---|
| D1 white-label 1 a 1 | Arquitectura completa; no hay historia de marketplace |
| D2 dominio propio | EP1-09 |
| D3 clonable + `tenant_id` | EP1-01, EP1-12, riesgo de Épica 1 |
| D4 sidebar y login no obvio | EP1-04, §6 en E2 |
| D5 monetización | EP1-11, EP5-08; EP4-13 fuera |
| D6 leads como eventos | EP4-01 a EP4-05 |
| D7 slideshow estándar + clip on-demand | EP5-06, EP5-07, EP5-05 |
| D8 SEO rector | EP3-04 a EP3-07, EP3-10 |
| D9 tema en código | EP1-06 (criterio negativo), EP1-07 (excepción acotada) |
| D10 créditos | EP1-11, EP5-08 |
| D11 mini-CRM | EP4-06, EP4-07 |
| D12 `page_view` | EP4-01, EP4-09 |
| D13 WhatsApp por tenant | EP1-06, EP4-02 |
| D14 apartado / vendido | EP2-06, EP3-08, EP3-09 |
| D15 filtros | EP3-02, EP2-03, EP2-04 |
| D16 VIN y banderas | EP2-09, EP3-03 |

Ninguna decisión cerrada quedó sin historia. Ninguna historia contradice una decisión cerrada.

---

## Qué debes validar antes de E2

Responde en este archivo con `[VALIDADO: …]` / `[RECHAZADO: …]` y agrega observaciones con `>> OBS:`.

**Bloqueantes de E2 y E3 (si cambian, hay que rehacer pantallas o schema):**

1. **C1 / S7 — consignación como bandera interna y no como estado.** [ ]
2. **C3 / S8 — separar leads, intenciones y vistas en el reporte.** [ ]
3. **S12 — URL plana `/vehiculos/{slug}`** en lugar de anidarla bajo la categoría. [ ]
4. **S13 — marcas y modelos normalizados** con opción de agregar sobre la marcha. [ ]
5. **EP2-02 — los 8 campos obligatorios para publicar** (marca, modelo, año, kilometraje, categoría, precio o "a consultar", ≥1 foto, descripción). ¿Falta o sobra alguno? [ ]
6. **EP2-04 — lista cerrada de niveles de blindaje.** Confirmar la lista real con AFYSA; hoy está como propuesta. [ ]
7. **KPI 1 — ¿mide captura mínima publicable o captura completa?** (ver riesgo de Épica 2). [ ]

**No bloqueantes, pero conviene cerrarlos ya:**

8. C2 / EP2-12 — acción "Marcar revisado" para hacer medible el KPI 2. [ ]
9. C4 — ruta de login fuera de `robots.txt`. [ ]
10. C5 / S10 — logo y favicon subibles desde el admin. [ ]
11. S9 — reposición de créditos también en fotos rechazadas por alteración. [ ]
12. S11 — sin banner de cookies mientras no haya analítica con cookies. [ ]
13. EP5 — separar captura de procesamiento AI (ver riesgo de Épica 5). [ ]
14. EP4-08 — ¿a qué correos llegan los avisos de lead nuevo en AFYSA? [ ]

---

## Supuestos del §3 que siguen abiertos y siguen sin bloquear E2/E3

- **S1** dominio AFYSA — bloquea E5, no E2/E3.
- **S2** volumen de inventario — bloquea el plan de carga en E5.
- **S3** campos del formulario de blindaje — usado con el default; confirmar si suman presupuesto y plazo.
- **S4** fecha de lanzamiento — E5 usará tiempos relativos.
- **S5** usuarios por tenant — usado con el default (varias cuentas, permisos idénticos).
- **S6** aviso de privacidad — resuelto parcialmente por S11 en cuanto al banner de cookies.
