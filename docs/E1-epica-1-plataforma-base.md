# E1 · Épica 1 — Plataforma y base
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E1 · Documento Maestro v3 · Piloto AFYSA**
Lee primero `00-CONTRADICCIONES-Y-SUPUESTOS.md`.

---

## Objetivo

Que un lote nuevo pase de cero a "sitio en línea con panel funcional" en menos de un día de trabajo, con el aislamiento por `tenant_id` garantizado desde la primera tabla, de modo que la consolidación de fase B (D3) sea un cambio de despliegue y no una migración de datos.

**Criterio de éxito de la épica:** clonar el proyecto base para un tenant nuevo y tenerlo con dominio, login, ajustes y aviso de privacidad operativos, sin escribir SQL a mano.

## Alcance

**Dentro:** tenants, dominios, cuentas de usuario, autenticación, ajustes del sitio, activación de módulos, aviso de privacidad, saldo de créditos, identidad (logo/favicon), runbook de clonado.
**Fuera:** roles granulares (fase B), billing self-service (descartado), cuentas de comprador (descartado), bitácora de auditoría completa (post-piloto).

---

## Historias

### EP1-01 · Alta de tenant · `MVP-crítico`
**Como** operador de plataforma **quiero** dar de alta un lote nuevo con sus datos base **para** que su instancia quede operativa sin tocar código ni SQL.

Criterios de aceptación:
- Formulario con: nombre comercial, slug interno, dominio principal, estado (`borrador` / `activo` / `suspendido`), créditos AI iniciales, módulos activos.
- Al guardar se crea la fila en `tenants` y una fila en `site_settings` con valores vacíos pero estructuralmente válidos.
- El slug interno es único y queda bloqueado tras la primera publicación.
- Un tenant en `borrador` no sirve sitio público. Pasa a `activo` solo si tiene ≥1 categoría, ≥1 vehículo publicado, WhatsApp y teléfono cargados. El sistema muestra qué falta.

Dependencias: ninguna. **Bloquea toda historia de todas las épicas.**

---

### EP1-02 · Suspender y reactivar un tenant · `MVP`
**Como** operador **quiero** suspender un lote **para** cortar el servicio por impago sin destruir su información.

Criterios de aceptación:
- Suspendido: el sitio público responde una página estática de mantenimiento con HTTP 503 y `Retry-After` (503, no 404 — un 404 prolongado desindexa el sitio y castiga al cliente incluso después de pagar).
- El admin puede iniciar sesión pero ve un aviso bloqueante en lugar del panel.
- Reactivar restaura todo sin pérdida de datos ni de posicionamiento.
- Cambio de estado queda registrado con usuario y fecha.

Dependencias: EP1-01.

---

### EP1-03 · Cuentas de usuario del tenant · `MVP-crítico`
**Como** operador **quiero** crear varias cuentas para el mismo lote con permisos idénticos (S5) **para** que el cliente no comparta una contraseña entre empleados.

Criterios de aceptación:
- Invitación por correo; el usuario define su propia contraseña (el operador nunca la conoce).
- Una cuenta pertenece a exactamente un tenant en fase A.
- Desactivar una cuenta la deja sin acceso pero conserva su historial de acciones (los cambios de estado de vehículos deben seguir atribuidos).
- La tabla incluye ya una columna `role` con un único valor válido (`admin`), para que fase B agregue roles sin migrar.

Dependencias: EP1-01.

---

### EP1-04 · Login en ruta no obvia · `MVP-crítico`
**Como** admin del tenant **quiero** entrar por una URL que no esté enlazada desde el sitio **para** reducir la exposición del panel (D4).

Criterios de aceptación:
- La ruta se define por tenant en configuración (no hardcodeada, no `/admin`, no `/login`).
- No hay enlace a ella desde ninguna página pública, ni en el footer.
- La página lleva `<meta name="robots" content="noindex,nofollow">` y está excluida del sitemap.
- **No aparece en `robots.txt`** (C4).
- Rate limit: 5 intentos fallidos por IP en 15 minutos → bloqueo temporal con mensaje neutro que no revela si el correo existe.
- Sesión expira por inactividad a las 12 horas.

Dependencias: EP1-03.

---

### EP1-05 · Recuperar contraseña · `MVP`
**Como** admin **quiero** restablecer mi contraseña por correo **para** no depender del operador.

Criterios de aceptación:
- Enlace de un solo uso con caducidad de 60 minutos.
- El mensaje de "correo enviado" es idéntico exista o no la cuenta.
- Al restablecer, se cierran las demás sesiones activas.

Dependencias: EP1-03.

---

### EP1-06 · Ajustes del sitio · `MVP-crítico`
**Como** admin **quiero** editar los datos de contacto de mi lote **para** que el sitio muestre información real sin pedir ayuda técnica.

Criterios de aceptación:
- Campos: WhatsApp único del lote (D13), teléfonos fijos, correo, horarios por día, dirección, coordenadas del mapa, enlaces a redes sociales.
- WhatsApp se valida en formato E.164 (`+52...`) y es obligatorio para poder publicar.
- Los cambios se reflejan en el sitio sin nuevo despliegue.
- **La pantalla no contiene ningún control de color, tipografía, espaciado ni layout** (D9).
- Guardar sin WhatsApp es posible en `borrador`, imposible en `activo`.

Dependencias: EP1-01.

---

### EP1-07 · Identidad del lote (logo y favicon) · `MVP`
**Como** admin **quiero** subir el logo y el favicon de mi lote **para** que el sitio y los videos lleven mi marca sin depender de un despliegue.

Criterios de aceptación:
- Se suben logo claro, logo oscuro y favicon. Nada más (C5 / S10).
- El logo se usa en header, footer, marca de agua del slideshow y como fallback de Open Graph.
- Formatos aceptados: SVG, PNG con transparencia. Se valida tamaño mínimo.

Dependencias: EP1-01.

---

### EP1-08 · Activar el módulo de Servicios especiales · `MVP`
**Como** operador **quiero** encender o apagar el módulo por tenant **para** que solo los lotes que lo necesitan lo vean (§5, apagado por default).

Criterios de aceptación:
- Apagado por default en todo tenant nuevo.
- Encendido: aparece la sección en el sidebar y la ruta pública dedicada existe y entra al sitemap.
- Apagado después de haber estado publicado: la ruta responde **410 Gone**, no 404, y sale del sitemap.
- Para AFYSA se activa con el servicio "Solicitud de blindado".

Dependencias: EP1-01.

---

### EP1-09 · Dominio, SSL y capa de pre-rendering · `MVP-crítico`
**Como** operador **quiero** conectar el dominio del lote con su capa de pre-rendering **para** que el sitio sea indexable (R1, D2).

Criterios de aceptación:
- Dominio apuntado con SSL válido y renovación automática.
- Redirección canónica: una sola versión gana (con o sin `www`), la otra responde 301.
- La capa de pre-rendering está activa antes de la primera indexación.
- Verificación aceptada: `curl` con user-agent de Googlebot sobre una ficha de vehículo devuelve HTML con título, descripción, precio y JSON-LD ya presentes en el código fuente, sin ejecutar JavaScript.
- La caché de pre-rendering se invalida al publicar o despublicar un vehículo.

Dependencias: EP1-01. **Bloquea el KPI 4.**

---

### EP1-10 · Aviso de privacidad por tenant · `MVP`
**Como** admin **quiero** una página de aviso de privacidad editable **para** cumplir LFPDPPP sin depender de desarrollo (S6).

Criterios de aceptación:
- Plantilla precargada con los datos del tenant sustituidos automáticamente (razón social, domicilio, correo del responsable).
- URL propia, enlazada desde el footer y desde **cada** formulario.
- Muestra fecha de última actualización.
- El texto final es responsabilidad legal del cliente; el sistema lo hace evidente con un aviso en el admin.
- Sin banner de cookies mientras no exista analítica con cookies (S11).

Dependencias: EP1-01.

---

### EP1-11 · Saldo de créditos AI visible · `MVP`
**Como** admin **quiero** ver mi saldo de créditos y en qué se han gastado **para** decidir si compro un paquete adicional (D10).

Criterios de aceptación:
- Saldo actual, consumo del mes en curso, y detalle por operación (tipo, vehículo, fecha, usuario).
- El operador asigna o recarga créditos; el admin nunca se autoasigna.
- Aviso visible cuando el saldo baja de un umbral configurable.

Dependencias: EP1-01. Consumo se escribe en Épica 5.

---

### EP1-12 · Runbook de clonado de tenant · `MVP-crítico`
**Como** operador **quiero** un procedimiento reproducible para clonar el proyecto base **para** que dar de alta un lote nuevo no dependa de la memoria de nadie (D3).

Criterios de aceptación:
- Documento paso a paso: clonar proyecto Lovable, crear proyecto Supabase, ejecutar el SQL de E3, definir el tema en código (D9), cargar identidad, conectar dominio y pre-rendering, crear cuentas, verificar checklist de publicación.
- Tiempo objetivo: < 1 día de trabajo por tenant.
- Cada clon anota su versión del proyecto base, para saber qué mejoras le faltan (mitiga R2).

Dependencias: E3, E4.

---

### EP1-13 · Bitácora de acciones del admin · `post-piloto`
Registro de quién cambió qué y cuándo, más allá de los cambios de estado de vehículos. En MVP se cubre parcialmente con `vehicle_status_history` y `created_by` / `updated_by`.

---

## Dependencias hacia otras épicas

| Esta épica entrega | Lo necesita |
|---|---|
| `tenants` + `tenant_id` + RLS | Todas |
| Autenticación y sesión | Épicas 2, 4, 5 (todo el admin) |
| `site_settings` (WhatsApp, teléfonos) | Épica 3 (footer, contacto), Épica 4 (WhatsApp precargado) |
| Módulo de servicios activo | Épica 3 (página de blindaje), Épica 4 (formulario S3) |
| Dominio + pre-rendering | Épica 3 (KPI 4) |
| Saldo de créditos | Épica 5 (débito y bloqueo) |
| Logo | Épica 5 (marca de agua del slideshow) |

---

## Trazabilidad

| Historia | Origen en el Documento Maestro |
|---|---|
| EP1-01 | §4 (operador), D3 |
| EP1-02 | §4 (activación/suspensión) |
| EP1-03 | §4, S5 |
| EP1-04 | D4, §6 |
| EP1-05 | §4 (implícito en cuentas) |
| EP1-06 | §6 (Ajustes), D9, D13 |
| EP1-07 | §8 (logo en slideshow), C5/S10 |
| EP1-08 | §5 (Servicios especiales), §6 |
| EP1-09 | D2, R1, §5 (SEO), KPI 4 |
| EP1-10 | S6, §5 |
| EP1-11 | D10, D5 |
| EP1-12 | D3, R2 |
| EP1-13 | §11 (fase B) |

---

## Riesgo propio de la épica

En fase A la tabla `tenants` tendrá **una sola fila** por proyecto. El riesgo real no es el multi-tenant: es que, al haber un solo tenant, alguien "ahorre" el `tenant_id` en una consulta o en una inserción, y en fase B aparezcan filas huérfanas imposibles de consolidar. Mitigación: `tenant_id NOT NULL` con `DEFAULT` resuelto por función, RLS activa desde el primer día aunque parezca redundante, y ninguna consulta del cliente que filtre por tenant desde el frontend.
