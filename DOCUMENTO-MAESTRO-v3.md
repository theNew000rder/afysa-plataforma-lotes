# DOCUMENTO MAESTRO — Plataforma White-Label para Lotes de Seminuevos
**Versión 3.0 · 11 de agosto de 2026 · Piloto: AFYSA (afysa.net)**
**Este archivo reemplaza al PRD v2 y al kickoff. Es la única fuente de verdad.**

**Uso:** en cada nueva conversación, sube únicamente este archivo y pega el Prompt Maestro (§14) + el prompt del entregable que toque (§15). Un entregable por sesión; valida cada uno antes del siguiente. Método de validación: responde las marcas en el propio documento (`[VALIDADO: …]` / `[RECHAZADO: …]`) y agrega observaciones con el prefijo `>> OBS:`.

---

## 1. Visión del producto

Plataforma white-label que le da a cada lote de autos seminuevos (nicho inicial: vehículos blindados y premium en México) su propio sitio web profesional con dominio propio, administrado sin conocimientos técnicos mediante un panel de formularios simples — no un page builder. Valor central: inventario actualizado a diario, publicable y compartible digitalmente, sin depender de Mercado Libre, con evidencia medible de los leads generados.

Modelo 1 a 1: cada dominio muestra solo el inventario de su lote. **No existe ni existirá marketplace central.** La arquitectura de datos es multi-tenant desde el día uno con un único fin: consolidar la operación en una sola app cuando el número de tenants lo exija (fase B), sin migrar datos.

## 2. Registro de decisiones (cerradas — no reabrir)

| # | Decisión |
|---|----------|
| D1 | White-label por lote, 1 a 1. Marketplace descartado permanentemente. |
| D2 | Dominio propio por lote (existente o adquirido con nuestra ayuda). AFYSA migrará a .com o .mx (pendiente de cliente — ver S1). |
| D3 | Fase A: proyecto base Lovable + Supabase clonable por lote. Fase B: consolidación en una sola app al llegar a ~5 tenants. `tenant_id` en todas las tablas desde hoy. |
| D4 | Admin con sidebar y formularios por sección. Login en ruta no obvia. |
| D5 | Monetización: setup + mensualidad (incluye créditos AI base) + paquetes de créditos por volumen. Sin % sobre ventas (inauditable). Fee por lead calificado vía WhatsApp Business API: exploración futura. |
| D6 | Leads capturados en BD como eventos, visibles en dashboard con seguimiento (D11). |
| D7 | Video slideshow como estándar del MVP. Clip generativo 3–5 s como add-on on-demand en créditos, con revisión humana obligatoria; si altera el vehículo se descarta y se repone el crédito. |
| D8 | SEO como constraint rector: URL propia por vehículo, meta tags dinámicos, schema.org/Vehicle, sitemap automático, Open Graph. |
| D9 | Tema visual (colores, tipografía, layout) definido en código al clonar cada tenant. El admin edita contenido, nunca diseño. |
| D10 | Créditos AI: base incluida en mensualidad + paquetes; contador de consumo por tenant. |
| D11 | Mini-CRM: leads con estado (nuevo / contactado / cerrado) y notas. Sin pipeline completo. |
| D12 | Tracking de vistas: evento `page_view` por ficha de vehículo — requerido para la métrica "vehículos más vistos" del dashboard. |
| D13 | WhatsApp: número único por tenant (en site_settings). El schema incluye desde hoy columna opcional de WhatsApp por vehículo, vacía y sin UI en MVP ("personalizable después" sin migración). |
| D14 | Estado "apartado": visible en el sitio público con etiqueta "Apartado". "Vendido": oculto por completo, con redirect de su URL a la categoría. |
| D15 | Filtros del catálogo público: marca/modelo y nivel de blindaje. Sin filtro de precio ni de año en MVP. |
| D16 | VIN como campo interno opcional (nunca público) + tres banderas visibles por unidad: certificado, libre de gravamen, dictamen disponible. |

## 3. Supuestos activos [SUPUESTO — corregir aquí mismo cuando tengas el dato]

- **S1 — Dominio AFYSA:** .com vs .mx sin confirmar por el cliente. No bloquea desarrollo; bloquea lanzamiento (E5).
- **S2 — Volumen de inventario AFYSA:** desconocido. Default de planeación: ≤ 80 unidades, carga manual asumible en 1–2 días. Si es mayor, replantear el plan de carga en E5.
- **S3 — Formulario de Solicitud de blindado:** campos default — nombre, teléfono/WhatsApp, email, vehículo a blindar (marca/modelo/año), nivel deseado, comentarios. Confirmar con AFYSA si requieren presupuesto o plazo.
- **S4 — Fecha de lanzamiento:** sin definir. El checklist E5 se planeará en tiempos relativos (semana −2, −1, 0) hasta tener fecha real.
- **S5 — Usuarios por tenant:** default — varias cuentas con permisos idénticos (sin roles diferenciados). Si AFYSA quiere una sola cuenta, se limita en el alta, no en el schema.
- **S6 — Aviso de privacidad (LFPDPPP):** página por tenant (plantilla editable) enlazada desde footer y formularios con checkbox de consentimiento; banner de cookies solo si hay analytics con cookies. Revisión legal final del lado del cliente.

## 4. Usuarios y roles

**Admin del tenant:** acceso total a inventario, contenido, leads y ajustes. Sin rol de vendedor en MVP (datos sensibles); roles granulares en fase B. **Operador de plataforma:** alta de tenants, dominios, activación/suspensión, asignación de créditos. **Comprador final:** anónimo, sin cuentas.

## 5. Sitio público (frontend por lote)

Secciones del cascarón, contenido editable desde el admin: **Home** (hero, categorías destacadas, vehículos destacados, propuesta de valor). **Catálogo** (listado agrupado por categorías, filtros según D15). **Ficha de vehículo** (ficha técnica, galería, video, sellos de confianza D16, botones de contacto con tracking). **Nosotros**. **Contacto** (mapa, WhatsApp, teléfonos, horarios, formulario). **Servicios especiales** — módulo activable por tenant, apagado por default; para AFYSA: "Solicitud de blindado" como página propia con URL dedicada (su servicio core debe rankear por sí mismo), formulario según S3.

**Taxonomía:** dos ejes normalizados a nivel dato — tipo de vehículo y nivel de blindaje como atributos/tags — con categorías de presentación libres por tenant encima. Categorías AFYSA: Autos Blindados, Camionetas Blindadas, Pick Up's Blindadas, Autos Clásicos, Vehículos sin Blindaje, Lanchas y Motos.

**Estados en público:** disponible y apartado (con etiqueta) visibles; vendido oculto con redirect (D14).

**SEO:** renderizado indexable con meta tags dinámicos + capa de pre-rendering a nivel dominio (R1), URLs limpias por vehículo, sitemap.xml automático, schema.org/Vehicle por unidad.

## 6. Panel de administración

Sidebar: **Inventario** (categorías como nivel superior, vehículos dentro; vista de inventario histórico completo). **Nosotros** (formulario de la sección). **Contacto** (datos y ubicación). **Servicios especiales** (visible solo si el tenant lo tiene activo). **Leads** (tabla filtrable con estado y notas + métricas del mes). **Ajustes** (WhatsApp, teléfonos, redes, horarios — sin controles de diseño, D9). Login en ruta no obvia (D4).

## 7. Inventario (sección crítica)

Flujo de alta: datos técnicos → información comercial → fotos → procesamiento AI opcional → publicar. Objetivo: < 5 minutos de captura sin contar fotos.

| Grupo | Campos |
|-------|--------|
| Identificación | Marca, modelo, versión/trim, año, color exterior, color interior |
| Mecánica | Kilometraje, transmisión, combustible, motor, tracción |
| Blindaje (atributos) | ¿Blindado?, nivel (III…VR4), blindadora, de planta vs. post-venta, certificación/dictamen |
| Comercial | Precio (interfaz solo MXN; columna currency en BD con default MXN), visibilidad de precio (visible por default, opción "a consultar"), estado (disponible / apartado / vendido / consignación), destacado, WhatsApp opcional por vehículo (D13, sin UI en MVP) |
| Contenido | Descripción, características destacadas, galería ordenable, video |
| Legal/confianza | VIN interno opcional; banderas: certificado, libre de gravamen, dictamen disponible (D16) |

Los vehículos nunca se borran: historial de cambios de estado con fecha (tabla `vehicle_status_history`), visible en el admin aunque el público solo vea disponibles/apartados publicados. Consignación: solo un estado, sin flujo especial en MVP. Migración inicial: captura manual (nosotros o el cliente) al lanzar; carga masiva desde su histórico en V2.

## 8. Pipeline AI (fotos y video)

**Fotos:** mejora automática (iluminación, nitidez), reemplazo de fondo por fondo estándar del lote, difuminado de placas, vía API externa; originales siempre conservadas. Patrón de referencia de la industria automotriz: extracción del vehículo + relight + fondo de estudio virtual + placa. Proveedor a especificar en E4.

**Regla dura:** la AI nunca altera el vehículo — no cambia color, no borra defectos, no inventa ángulos ni partes. Discrepancia foto-vehículo = riesgo de confianza y legal.

**Video:** slideshow (Ken Burns + música libre de regalías + logo del lote) como estándar. Clip generativo 3–5 s solo como add-on on-demand (D7).

**Costos:** créditos según D10, con contador por tenant.

## 9. Leads y medición

Eventos en BD: `page_view` (fichas, D12), `whatsapp_click` (mensaje pre-cargado con el vehículo), `phone_click`, `form_submit`, `service_request`. Cada evento guarda tenant, vehículo (si aplica), fecha y datos del formulario. Los leads con datos de contacto entran al mini-CRM (D11). Dashboard: leads del mes, leads por vehículo, vehículos más vistos. Es el argumento de renovación de la mensualidad.

## 10. KPIs del piloto

**(1)** Tiempo de publicación de un vehículo < 5 min (sin fotos). **(2)** Frescura: ≥ 90% de unidades publicadas revisadas en los últimos 7 días. **(3)** Leads: solo medición y baseline, sin meta comprometida. **(4)** Indexación: 100% de fichas indexadas por Google en 2 semanas — valida R1.

## 11. Fuera de alcance

**Permanente:** marketplace/agregador central. **Fase B / futuro:** app multi-tenant única; roles granulares; app móvil (consulta y actualización de estado); publicación cruzada (ML tiene API pública; FB Marketplace de vehículos solo vía partners — verificar en su momento); CRM con pipeline. **Descartado:** billing self-service, cuentas de compradores, financiamiento. **On-demand:** video generativo real.

## 12. Riesgos

**R1 — Indexabilidad en Lovable:** desarrollo 100% en Lovable (requisito). Los sitios se renderizan con JavaScript en el navegador; los buscadores indexan mejor HTML ya renderizado. Mitigación sin salir de Lovable: meta tags dinámicos + capa de pre-rendering a nivel dominio (servicio tipo Prerender/worker que entrega HTML renderizado a los crawlers). El KPI 4 la verifica en el piloto; si falla, se ajusta la capa, no la herramienta. **R2 — Mantenimiento fase A:** mejoras replicadas manualmente por clon; disparador de fase B: ~5 tenants. **R3 — Valor percibido:** el reporte de leads del mes 1 ancla la renovación.

## 13. Entregables (en orden; cada uno alimenta al siguiente)

| # | Entregable | Contenido |
|---|-----------|-----------|
| E1 | Épicas e historias de usuario | 5 épicas (Plataforma/base, Inventario, Sitio público SEO, Leads/mini-CRM, AI) con historias, criterios de aceptación, prioridad y dependencias |
| E2 | Prediseño de interfaz | Wireframes + especificación de pantallas del sitio público y del admin, mobile-first |
| E3 | Esquema de BD Supabase | SQL multi-tenant con RLS, diagrama de relaciones, índices, políticas explicadas |
| E4 | Prompts para Lovable por épica | Secuencia incremental con criterio de "terminado" por bloque + instrucciones de pre-rendering fuera de Lovable |
| E5 | Checklist de lanzamiento AFYSA | Dominio/DNS, pre-rendering e indexación, carga de inventario, LFPDPPP, datos reales, aceptación del cliente, medición mes 1 |

Orden de construcción del desarrollo: Inventario + Sitio público primero y completos; AI al final del MVP (requiere fotos reales para probarse).

## 14. Prompt Maestro (pégalo siempre primero en cada sesión)

```
Contexto: actúas como mi arquitecto de producto para la plataforma
white-label de lotes de seminuevos (piloto: AFYSA). Adjunto el DOCUMENTO
MAESTRO v3, única fuente de verdad. Las decisiones D1–D16 están cerradas;
los [SUPUESTO] S1–S6 usan su default salvo que el documento diga otra cosa.

Reglas de trabajo:
- No reabras decisiones cerradas salvo contradicción real; si la detectas,
  señálala antes de producir nada.
- Lo no definido: decláralo [SUPUESTO] y continúa, o pregunta solo si
  bloquea el entregable.
- Consistencia obligatoria: tenant_id en todas las tablas, SEO rector (D8),
  tema en código no en admin (D9), 100% Lovable con pre-rendering (R1).
- Entrega un archivo .md descargable, en español, con versión y fecha.
- Al final, lista qué debo validar antes del siguiente entregable.

Hoy trabajamos únicamente el entregable indicado a continuación.
```

## 15. Prompts por entregable

### E1 — Épicas e historias
```
Produce E1: documento de épicas e historias de usuario.
- 5 épicas: Plataforma/base (auth, tenants, ajustes), Inventario,
  Sitio público SEO, Leads/mini-CRM, AI (fotos + slideshow + add-on).
- Por épica: objetivo, historias "Como [rol] quiero [acción] para
  [beneficio]", criterios de aceptación verificables, prioridad
  (MVP-crítico / MVP / post-piloto) y dependencias.
- Roles disponibles: admin del tenant, operador de plataforma, comprador
  anónimo. Orden: Inventario + Sitio público completos antes de AI.
- Cierra con trazabilidad: cada historia mapeada a la sección del
  Documento Maestro que la origina.
```

### E2 — Prediseño de interfaz
```
Produce E2: prediseño de interfaz del white-label (adjunto también E1
validado).
- Sitio público, mobile-first: Home, Catálogo con filtros D15, Ficha de
  vehículo (galería, ficha técnica, etiqueta Apartado, sellos D16,
  botones de contacto con tracking), página de Servicio especial
  (Blindado AFYSA con formulario S3), Nosotros, Contacto.
- Admin: sidebar del §6, alta de vehículo en pasos (<5 min), vista de
  inventario histórico, tabla de leads con estado y notas.
- Formato: wireframes en HTML/imagen esquemática + especificación escrita
  por pantalla (componentes, estados vacíos, validaciones).
- Recuerda D9: personalizable por tenant = logo, textos y fotos; nunca
  layout ni colores desde el admin.
```

### E3 — Esquema de base de datos
```
Produce E3: esquema completo de Supabase (adjunto E1 y E2 validados).
- SQL ejecutable: tenants, users (vinculado a auth.users, múltiples
  cuentas por tenant con permisos idénticos — S5), categories, vehicles
  (todos los campos del §7, incluidos VIN interno, banderas D16,
  visibilidad de precio, currency default MXN, whatsapp opcional D13),
  vehicle_status_history, media (originales + procesadas + videos, con
  orden), content_blocks, services, leads, lead_events (page_view,
  whatsapp_click, phone_click, form_submit, service_request, con
  vehicle_id opcional), site_settings, ai_credit_usage.
- RLS completo: admin solo su tenant; lectura pública solo de vehículos
  publicados disponibles/apartados; escritura de lead_events desde
  anónimos permitida y acotada.
- Índices para catálogo público y dashboard de leads. Diagrama de
  relaciones (mermaid) y cada política RLS explicada en una línea.
- Los vehículos nunca se borran; justifica cómo el historial soporta la
  vista de inventario completo del admin.
```

### E4 — Prompts para Lovable
```
Produce E4: secuencia de prompts para Lovable (adjunto E1, E2 y E3
validados).
- Orden: (1) proyecto base + auth + login en ruta no obvia, (2) schema E3
  en Supabase, (3) admin de inventario (categorías > vehículos, alta en
  pasos, historial), (4) admin de contenido (Nosotros, Contacto,
  Servicios especiales), (5) sitio público SEO (meta tags dinámicos,
  URLs limpias, schema.org/Vehicle, sitemap, redirects de vendidos,
  etiqueta Apartado, filtros D15), (6) leads y tracking (incluye
  page_view) + mini-CRM, (7) pipeline AI de fotos + slideshow + contador
  de créditos, (8) ajustes y pulido.
- Cada prompt: contexto mínimo para Lovable, instrucción, qué NO hacer
  (no page builder, no localStorage, no inventar campos), criterio de
  "terminado" verificable antes de avanzar.
- Al final: configuración de la capa de pre-rendering en el dominio y
  cómo verificar indexación (KPI 4).
```

### E5 — Checklist de lanzamiento AFYSA
```
Produce E5: checklist de lanzamiento del piloto (adjunto E1–E4).
- Secciones: dominio y DNS (resolver S1, SSL), capa de pre-rendering y
  prueba de indexación, carga manual del inventario inicial (S2:
  responsable y duración estimada), aviso de privacidad + checkboxes
  (S6), datos reales de contacto y WhatsApp, revisión de contenido de
  Nosotros/Blindado, criterios de aceptación firmables por el cliente,
  plan de medición del mes 1 (baseline de leads, KPIs §10).
- Formato: checklist accionable con responsable por ítem (yo / cliente /
  Claude en sesión). Tiempos relativos (semana −2, −1, 0) hasta que S4
  tenga fecha real.
```
