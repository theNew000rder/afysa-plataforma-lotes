# E4 · Prompts de ejecución por herramienta

**Versión 1.0 · 14 de agosto de 2026**
**Sustituye a la sección "E4 — Prompts para Lovable" del §15 del `DOCUMENTO-MAESTRO-v3.md`.**
Presupone E1 (`../E1-*.md`), E2 (`../E2-*.md`) y E3 (`../E3-esquema-base-de-datos.md`, `../E3-schema.sql`) validados.

---

## 0 · Cambio de arquitectura respecto al Documento Maestro

El Documento Maestro (D3, EP1-12) describe la Fase A como "proyecto base **Lovable + Supabase** clonable por lote" sin distinguir cómo se conectan ambas piezas. Esta carpeta fija esa decisión, no reabre D3:

> **El backend es un proyecto Supabase autogestionado, NO Lovable Cloud.** Lovable Cloud es la integración de Supabase gestionada *dentro* de Lovable: es cómoda, pero no expone el proyecto a un servidor MCP externo. Como queremos que **Claude Code configure y mantenga la base de datos de forma automatizada** (migraciones, RLS, Storage, Edge Functions) usando el **Supabase MCP**, el proyecto Supabase se crea y se administra fuera de Lovable, y Lovable se conecta a él como a cualquier proyecto Supabase externo (URL + `anon key`, integración nativa "Connect Supabase" de Lovable). Esto no cambia ninguna decisión cerrada (D1–D16): sigue siendo Lovable + Supabase, con `tenant_id` desde el día uno; solo cambia **quién administra el proyecto Supabase y con qué herramienta**.

Consecuencia práctica para el runbook de clonado (EP1-12): cada tenant nuevo requiere **un proyecto Supabase propio** (fase A, un proyecto por lote) creado y migrado por Claude Code vía MCP, cuya URL y `anon key` se pegan una sola vez en la integración de Supabase de Lovable.

## 1 · Por qué tres carpetas y no una por épica

Los prompts de E1 (§15 del Documento Maestro) asumían una sola herramienta (Lovable) tocando todo. Con el backend fuera de Lovable, cada historia de usuario se resuelve con trabajo en **una o más** herramientas distintas, y cada herramienta tiene su propio orden de ejecución interno que no coincide con el orden de las épicas:

| Carpeta | Quién ejecuta | Qué resuelve |
|---|---|---|
| [`supabase/`](supabase/) | Claude Code, usando el **Supabase MCP** | Todo lo que vive en el proyecto Supabase: schema, RLS, triggers, Storage, funciones RPC, Edge Functions, vistas. Es la traducción operativa de `E3-schema.sql`. |
| [`claude-code/`](claude-code/) | Claude Code, **sin** el Supabase MCP | Todo lo que no es ni Supabase ni Lovable: DNS/dominio/SSL, la capa de pre-rendering (R1), rate limiting de borde, invalidación de caché, verificación de indexación, el runbook de clonado. |
| [`lovable/`](lovable/) | Prompts para pegar en el chat de Lovable | El frontend: sitio público y panel de administración, consumiendo el proyecto Supabase ya provisionado. |

**Alcance:** estos prompts cubren las **62 historias MVP-crítico + MVP** de E1 (31 + 31). Las 7 historias `post-piloto` (EP1-13, EP2-15, EP4-12, EP4-13, EP5-07 completo on-demand, y las dos excepciones anotadas en Épica 3 §17) quedan fuera por decisión del propio Documento Maestro, no por omisión — no tienen prompt aquí.

## 2 · Orden de ejecución real (combina las tres carpetas)

Cada carpeta está numerada en su propio orden interno. El orden **real** de construcción intercala las tres, así:

```
supabase/01 → supabase/02 → supabase/03 → supabase/04 → supabase/05
    → supabase/06 → supabase/07 → supabase/08 → supabase/09 → supabase/10
    → lovable/01 (conecta al proyecto ya provisionado y verificado)
    → lovable/02 → lovable/03 → lovable/04 → lovable/05
    → claude-code/01 (dominio) → claude-code/02 (pre-rendering, probar con 3 fichas reales — E1 §"Adelanto obligatorio")
    → lovable/06 → lovable/07 → claude-code/04 (invalidación de caché, depende de EP3-07/EP3-08 ya construidos)
    → lovable/08
    → lovable/09 → claude-code/03 (rate limiting, depende de que EP4-04/EP4-11 ya existan)
    → lovable/10
    → lovable/11 (Épica 5, al final del MVP — §13 del Documento Maestro)
    → claude-code/05 (verificación de indexación, KPI 4, dos semanas después del lanzamiento)
    → claude-code/06 (runbook de clonado: documenta y repite todo lo anterior para el siguiente tenant)
```

Razón del orden: Lovable no puede conectarse a un proyecto Supabase que no existe (§1), así que **todo `supabase/` va primero**. El pre-rendering (R1, el mayor riesgo técnico del proyecto) debe probarse en cuanto existan 3 fichas reales, no al final — por eso `claude-code/02` se intercala apenas el catálogo público (`lovable/06`) tiene contenido, y no se deja para el cierre. La Épica 5 (AI) va al final del MVP porque requiere fotos reales de AFYSA (§13 del Documento Maestro).

## 3 · Cómo usar cada prompt

- Cada archivo `.md` cubre un bloque de historias relacionadas (columna "Historias" en su encabezado) y trae **contexto, instrucción, qué NO hacer y criterio de terminado**, siguiendo el formato del Prompt Maestro (§14 del Documento Maestro).
- Antes de pegar un prompt, adjunta (o ten a mano) `E3-schema.sql` y `E3-esquema-base-de-datos.md` para los prompts de `supabase/`, y `E2-wireframes.html` + `E2-prediseno-interfaz.md` para los de `lovable/`.
- Un prompt por sesión/tarea; valida el criterio de terminado antes de pasar al siguiente, igual que E1–E3.
- Los nombres de tabla, columna y función citados en estos prompts son los de `E3-schema.sql` **literalmente** — si el schema cambia, estos prompts hay que revisarlos.

## 4 · Trazabilidad rápida por épica

| Épica | Dónde vive su trabajo |
|---|---|
| 1 · Plataforma y base | `supabase/01,02,06`, `lovable/01,02`, `claude-code/01,06` |
| 2 · Inventario | `supabase/03,04,05`, `lovable/03,04,05` |
| 3 · Sitio público y SEO | `supabase/04` (RLS pública), `lovable/06,07,08`, `claude-code/02,04,05` |
| 4 · Leads y mini-CRM | `supabase/07,08`, `lovable/09,10`, `claude-code/03` |
| 5 · AI | `supabase/05,09`, `lovable/11` |
