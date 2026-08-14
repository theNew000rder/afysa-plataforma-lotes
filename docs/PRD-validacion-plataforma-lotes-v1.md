# PRD de Validación — Plataforma White-Label para Lotes de Seminuevos
**Versión 1.0 · 11 de agosto de 2026 · Piloto: AFYSA (afysa.net)**
**Propósito de este documento:** validar que ambas partes entendemos lo mismo antes de escribir esquemas de base de datos y prompts de desarrollo. Todo lo marcado como **[VALIDAR]** requiere tu confirmación o la del cliente.

---

## 1. Visión del producto

Una plataforma white-label que le da a cada lote de autos seminuevos (nicho inicial: vehículos blindados y premium en México) su propio sitio web profesional, con su propio dominio, administrado sin conocimientos técnicos mediante un panel de formularios simples — no un page builder. El valor central: que el dueño del lote pueda mantener su inventario actualizado a diario, publicable y compartible digitalmente, sin depender de Mercado Libre ni de terceros, y con evidencia medible de los leads que su sitio le genera.

No es un marketplace en fase 1. No hay un buscador central entre lotes. Cada dominio muestra únicamente el inventario de su lote. La arquitectura de datos, sin embargo, se diseña multi-tenant desde el día uno para habilitar en el futuro tanto la operación centralizada (fase B) como un posible agregador tipo marketplace (fase C, no comprometida).

## 2. Registro de decisiones tomadas

| # | Decisión | Detalle |
|---|----------|---------|
| D1 | Modelo de producto | White-label por lote, no marketplace central. |
| D2 | Dominios | Cada lote usa su dominio propio (existente o adquirido con nuestra ayuda). AFYSA migrará a .com o .mx (por confirmar cuál). |
| D3 | Camino técnico | Fase A ahora: proyecto base (Lovable + Supabase) clonable por lote. Fase B después: consolidar en una sola app multi-tenant. El schema es multi-tenant desde hoy (`tenant_id` en todas las tablas) para que la migración A→B mueva solo el frontend, nunca los datos. |
| D4 | Admin | Panel con sidebar de secciones y formularios por sección. Login en ruta no obvia (no `/admin` literal). |
|>> OBS: D5 | Monetización | Setup inicial + mensualidad por lote. Cobro manual en MVP (sin billing self-service). El tenant tiene estado activo/suspendido. Podríamos llegar a un acuerdo con el lote para mantener la mensualidad mínima, y un porcentaje de las ventas que se generen a través de la plataforma. |
| D6 | Leads | Se capturan en base de datos: clics a WhatsApp, clics a teléfono, envíos de formulario y solicitudes de blindado, con vehículo asociado cuando aplique. Visibles en el dashboard. |
|>> OBS: D7 | AI en MVP | Sí, con alcance acotado: mejora de fotos vía API + video de 3 a 5 segundos para mostrar el vehiculo en movimiento (opcional). |
| D8 | Constraint rector | SEO primero. Cada vehículo con URL propia, meta tags dinámicos y datos estructurados schema.org/Vehicle. Diseño encapsulado: la personalización del lote (colores, logo, textos) nunca compromete el rendimiento ni la indexabilidad. |

## 3. Usuarios y roles

**Dueño/gerente del lote (admin del tenant):** gestiona inventario, contenido, leads y ajustes del sitio. **Vendedor [VALIDAR][RECHAZADO: bo es necesario a un rol de vendedor en esta versión hay muchos datos sensibles que no se podrán compartir. A lo mejor en una segunda versión.]:** asumo que en MVP no hay rol diferenciado — todos los usuarios del tenant tienen los mismos permisos, y los roles llegan en fase B. Confirmar si AFYSA necesita que vendedores editen inventario sin ver leads o ajustes. **Operador de plataforma (tú):** da de alta tenants manualmente, configura dominios, activa/suspende. **Comprador final:** anónimo, navega el sitio público, contacta por WhatsApp/teléfono/formulario. No hay registro ni cuentas de compradores en MVP.

## 4. Sitio público (frontend por lote)

Secciones fijas del cascarón, con contenido editable desde el admin: **Home** (hero, categorías destacadas, vehículos destacados, propuesta de valor), **Catálogo** (listado con filtros, agrupado por categorías configurables), **Página de vehículo** (ficha técnica, galería, video, botones de contacto con tracking), **Nosotros** (historia, valor agregado, certificaciones — para AFYSA: ANCA, dictámenes, 50 años), **Contacto** (ubicación con mapa, WhatsApp, teléfonos, horarios, formulario) y **Solicitud de blindado** (formulario de cotización para blindar el vehículo del cliente — es un servicio, no una categoría del catálogo).>> OBS: solicitud de blindado es solo para AFYSA, los demas lotes no lo tienen por default. Y no se si manejarlo como una seccion adicional o un servicio especial dentro de la pagina de contacto.

Para AFYSA, las categorías replican su agrupación actual: Blindaje AFYSA (servicio), Autos Blindados, Camionetas Blindadas, Pick Up's Blindadas, Autos Clásicos, Vehículos sin Blindaje, Lanchas y Motos. Las categorías son configurables por tenant pero se apoyan en una taxonomía base normalizada **[VALIDAR: propongo tipo de vehículo + nivel de blindaje como ejes, con categorías de presentación libres encima]** ACEPTADO, el blindaje tiene diferentes niveles a nivel dato se puede manejar como un tag o atributo para no romper un futuro agregador.

Requisitos SEO no negociables del cascarón: renderizado indexable (SSR/SSG o pre-rendering — se especifica en los prompts de desarrollo, no se deja al azar del builder), URLs limpias por vehículo (`/autos/bmw-x5-2022-blindado-nivel-3`), sitemap.xml automático, meta tags y Open Graph por página, schema.org/Vehicle por unidad, y manejo de vehículos vendidos vía redirect a su categoría (no 404) para conservar autoridad acumulada. **[VALIDAR: ¿los vendidos se ocultan por completo o se muestran como historial "Vendidos" para credibilidad?]** SE OCULTAN POR COMPLETO, Pero en realidad los marcaría el administrador. No hay ventas a través del sitio.

## 5. Panel de administración

Sidebar con: **Inventario** (la sección crítica — ver §6), **Categorías**, **Contenido** (formularios para Home, Nosotros, Contacto, Blindado), **Leads** (tabla filtrable + métricas del mes), **Ajustes** (logo, paleta de colores dentro de un sistema de diseño acotado, redes sociales, horarios, datos de contacto, WhatsApp). Sin page builder: la personalización visual está encapsulada en variables del tema (colores, logo, tipografía dentro de opciones predefinidas) precisamente para proteger rendimiento y SEO (D8).
>> OBS: Estos titulos del sidebar no me gustan; inventario si, y dentro debería tener las categorias, y las categorias deberian ser un nivel arriba de los vehiculos. Una sección de nosotros para poder personalizar la sección; y así con cada una. Leads y ajustes me gusta; como consulta y seguimiento, un CRM muy sencillo; y en ajustes no se que iría por ahora. Si los colores y todo pero eso se define y se deja en el código.

## 6. Inventario (sección crítica)

Flujo de alta de un vehículo: datos técnicos → información comercial → fotos → procesamiento AI opcional → publicar. Objetivo: menos de 5 minutos de captura sin contar fotos.

**Campos propuestos [VALIDAR CADA UNO CON AFYSA]:**

| Grupo | Campos |
|-------|--------|
| Identificación | Marca, modelo, versión/trim, año, color exterior, color interior |
| Mecánica | Kilometraje, transmisión, combustible, motor, tracción |
| Blindaje | ¿Blindado? (sí/no), nivel (III, III+, IV, IV+, V, V+, VR4…), blindadora/marca del blindaje, de planta vs. post-venta, certificación/dictamen |
| Comercial | Precio, moneda (MXN/USD)>> OBS:solo mxn, precio visible u "a consultar" **[VALIDAR]** que sea una opcion dejar a consultar; pero por default si mostrar, estado (disponible / apartado / vendido / consignación), destacado (sí/no) |
| Contenido | Descripción, características destacadas (lista), galería de fotos ordenable, video |
| Legal/confianza | Serie/VIN (interno, no público) **[VALIDAR]**, "certificado", "libre de gravamen", dictamen disponible **[VALIDAR: qué sellos quiere mostrar AFYSA por unidad]** |
>> OBS: de la seccion de comercial y legal/confianza - me gusta que el inventario tambien exista una vista en el adminsitador para ver el inventario completo y que lleve el registro historico de cuando se vendió y así; aunque solo se muestren los disponibles y publicados. Pero sirve también para historico.

**Consignación [VALIDAR]:** asumo que en MVP es solo un estado del vehículo, sin flujo especial ni visibilidad para el consignante. Si AFYSA necesita más, es fase B. >> OBS:CORRECTO

**Migración inicial [VALIDAR]:** el inventario actual de AFYSA en Wix se captura manualmente en el nuevo sistema (decenas de unidades, asumible) o se requiere importación asistida. Definir quién lo hace y cuándo. >> OBS: lo haremos nosotros o el mismo cliente al momento de lanzar la primera versión. A lo mejor si ya tienen un historial haremos una carga masiva, pero por ahora no conocemos su estructura de datos en la que la almacenan. V2

## 7. Pipeline de fotos y video con AI (D7)

Al subir fotos, el admin puede aplicar por unidad: mejora automática (iluminación, nitidez), reemplazo de fondo por fondo estándar del lote, y difuminado de placas. Procesamiento vía API externa (tipo Replicate/fal.ai); las originales siempre se conservan. El video del MVP es un slideshow generado a partir de las fotos procesadas (transiciones tipo Ken Burns, música, logo del lote) — costo por unidad en centavos y resultado determinístico. Regla dura: la AI embellece pero no altera el vehículo (no cambia color, no borra defectos visibles, no inventa ángulos), porque una discrepancia foto-vehículo en venta de seminuevos es un problema de confianza y potencialmente legal. **[VALIDAR: el costo de procesamiento AI va incluido en la mensualidad o se cobra por uso al superar un límite].**
>> OBS: Me gusta este alcance y es SUPER IMPORTANTE que no se modifique el carro; podría ser el fondo, la nitidez, iluminación e investiga que sería lo mejor. A lo mejor en la mensualidad estará incluido X cantidad de creditos de IA; y dependiendo el uso y la cantidad de vehiculos habrá diferentes paquetes. Un ligero upsell en esos fees; pero garantizando la funcionalidad

## 8. Leads y medición (D6)

Todo punto de contacto genera un evento en base de datos: `whatsapp_click` (con mensaje pre-cargado que incluye el vehículo), `phone_click`, `form_submit`, `blindaje_request`. Cada evento guarda tenant, vehículo (si aplica), fecha y datos del formulario cuando existan. El dashboard muestra: leads del mes, leads por vehículo, vehículos más vistos. Esta sección es el argumento de renovación de la mensualidad: el reporte mensual que responde "¿por qué sigo pagando?".

## 9. KPIs del MVP

La capacidad que definiste ("base de datos e interfaz para actualizar inventario a diario y compartirlo digitalmente") se mide así: **(1) Tiempo de publicación** de un vehículo nuevo < 5 minutos (sin fotos). **(2) Frescura del inventario:** ≥ 90% de las unidades publicadas revisadas/actualizadas en los últimos 7 días. **(3) Leads generados:** baseline en el mes 1, meta de crecimiento a definir con el cliente. >> OBS: Es dificil generar o prometer crecimiento de leads sin marketing adicional; simplemente lo pondría como medición y sin definir; y que el puro SEO y la eficiencia de la plataforma ayude.**(4) Indexación:** 100% de las fichas de vehículo indexadas por Google dentro de 2 semanas de publicadas. **[VALIDAR: ¿aceptas estas cuatro como definición de éxito del piloto?]** ACEPTADO CON OBSERVACIONES

## 10. Fuera de alcance del MVP

Marketplace/agregador central; multi-tenancy en una sola app (fase B) >> OBS:RECHAZADO NO NECESITAMOS EL MARKETPLACE, ES MEJOR 1 A 1; billing self-service; cuentas de compradores >> OBS:No; roles granulares por usuario >> OBS:Si para fuerzas comerciales mas grandes; video generativo real >> OBS:on-demand; publicación cruzada a Mercado Libre/Facebook Marketplace >> OBS:podría ser no se si tengan apis; app móvil >> OBS: para futuras consultas y actualización de estado; financiamiento/crédito >> OBS:no; CRM completo (los leads se ven y exportan, no se gestionan con pipeline).>> OBS:no por ahora

## 11. Riesgos aceptados y supuestos abiertos

**R1 — Lovable y SEO:** Lovable genera SPAs por defecto; el requisito de indexabilidad debe forzarse explícitamente en los prompts o resolverse con pre-rendering. Si no se logra un renderizado indexable aceptable, el frontend público se construye fuera de Lovable (el admin sí permanece en Lovable sin riesgo). >> OBS: SE DEBE CONSTRUIR CON LOVABLE, No entiendo bien este requerimiento **R2 — Mantenimiento en fase A:** cada mejora al cascarón se replica manualmente por proyecto clonado; aceptable hasta ~5 tenants, doloroso después — la migración a fase B se dispara por número de tenants, no por fecha. **R3 — KPI blando del cliente:** el valor percibido por AFYSA aún no está anclado a un número; el reporte de leads del mes 1 es la herramienta para anclarlo. **S1 — Dominio AFYSA** (.com vs .mx) sin confirmar. **S2 — Volumen de inventario** de AFYSA sin cuantificar (afecta plan de migración). **S3 — Aviso de privacidad** y requisitos de datos personales (LFPDPPP) al capturar leads: se incluye plantilla editable por tenant, revisión legal pendiente del lado del cliente.>> OBS:considerar nota de LFPDPPP como modal de validacion de cookies o no se investiga la forma que se hace en todos lados.

## 12. Próximos entregables (tras validar este documento)

1. Esquema de base de datos Supabase multi-tenant con RLS (tablas: tenants, users, vehicles, categories, media, content_blocks, leads/events, site_settings).
2. Secuencia de 6–8 prompts incrementales para Lovable: base y auth → schema → admin de inventario → admin de contenido → frontend público SEO → leads y tracking → pipeline AI → ajustes de tema.
>> OBS: Necesitamos un prediseño de interfaz un poco; del white label y un diseño en base a epicas en lugar de solo prompts incrementales
