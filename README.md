# AFYSA — Plataforma White-Label para Lotes de Seminuevos

Documentación de producto (v2) de una **plataforma white-label** que le da a cada lote de autos seminuevos su propio sitio web profesional con dominio propio, administrado sin conocimientos técnicos mediante un panel de formularios simples.

**Piloto:** AFYSA (afysa.net) — nicho inicial: vehículos blindados y premium en México.

> Modelo **1 a 1**: cada dominio muestra solo el inventario de su lote. No existe ni existirá un marketplace central. La arquitectura de datos es multi-tenant (`tenant_id` en todas las tablas) desde el día uno, para consolidar la operación en una sola app cuando el volumen de tenants lo exija, sin migrar datos.

## Contenido del repositorio

| Archivo | Descripción |
|---|---|
| [`DOCUMENTO-MAESTRO-v3.md`](DOCUMENTO-MAESTRO-v3.md) | **Fuente única de verdad.** Visión, decisiones cerradas, supuestos, alcance del MVP. |
| [`00-CONTRADICCIONES-Y-SUPUESTOS.md`](00-CONTRADICCIONES-Y-SUPUESTOS.md) | Contradicciones detectadas y supuestos activos a validar con el cliente. |
| [`PRD-validacion-plataforma-lotes-v1.md`](PRD-validacion-plataforma-lotes-v1.md) | PRD de validación inicial. |
| [`E1-00-resumen-y-validacion.md`](E1-00-resumen-y-validacion.md) | Resumen de épicas, orden de construcción, ruta crítica y checklist de validación. |
| [`E1-epica-1-plataforma-base.md`](E1-epica-1-plataforma-base.md) | Épica 1 · Plataforma y base (tenant, cuentas, login, ajustes). |
| [`E1-epica-2-inventario.md`](E1-epica-2-inventario.md) | Épica 2 · Inventario (alta de vehículos, estados, taxonomía). |
| [`E1-epica-3-sitio-publico-seo.md`](E1-epica-3-sitio-publico-seo.md) | Épica 3 · Sitio público y SEO. |
| [`E1-epica-4-leads-crm.md`](E1-epica-4-leads-crm.md) | Épica 4 · Leads y mini-CRM. |
| [`E1-epica-5-ai.md`](E1-epica-5-ai.md) | Épica 5 · Pipeline AI (fotos y video). |
| [`E2-prediseno-interfaz.md`](E2-prediseno-interfaz.md) | Prediseño de interfaz (E2). |
| [`E2-wireframes.html`](E2-wireframes.html) | Wireframes navegables en HTML (E2). |
| [`E3-esquema-base-de-datos.md`](E3-esquema-base-de-datos.md) | Diseño del esquema de base de datos (E3). |
| [`E3-schema.sql`](E3-schema.sql) | Script SQL del esquema (E3). |

## Épicas del MVP

| Épica | MVP-crítico | MVP | Post-piloto | Total |
|---|---|---|---|---|
| 1 · Plataforma y base | 5 | 7 | 1 | 13 |
| 2 · Inventario | 7 | 7 | 1 | 15 |
| 3 · Sitio público y SEO | 9 | 7 | 1 | 17 |
| 4 · Leads y mini-CRM | 6 | 5 | 2 | 13 |
| 5 · AI | 4 | 5 | 2 | 11 |
| **Total** | **31** | **31** | **7** | **69** |

## Enfoque

- **Fase A:** proyecto base clonable por lote (Lovable + Supabase).
- **Fase B:** consolidación en una sola app al llegar a ~5 tenants, sin migrar datos.
- **SEO como constraint rector:** URL propia por vehículo, meta tags dinámicos, `schema.org/Vehicle`, sitemap automático, Open Graph.
- **Monetización:** setup + mensualidad (incluye créditos AI base) + paquetes de créditos por volumen.

---

*Documentación de producto. Cada entregable (E1–E5) se valida antes de pasar al siguiente.*
