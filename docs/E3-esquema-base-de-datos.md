# E3 · Esquema de base de datos (Supabase)
**Versión 1.0 · 11 de agosto de 2026**
**Entregable E3 · Documento Maestro v3 · Piloto AFYSA**
SQL ejecutable: `E3-schema.sql`. Presupone E1, E2 y `00-CONTRADICCIONES-Y-SUPUESTOS.md`.

---

## 1. Decisiones de diseño que conviene entender antes de leer el SQL

**1.1 · `tenant_id NOT NULL` en las 20 tablas de negocio, incluidos los catálogos.**
Brands, models, armor_levels y armorers podrían ser globales. Llevan `tenant_id` de todos modos porque D3 dice "en todas las tablas" y porque el costo de la duplicación en fase A es cero (cada tenant tiene su propia base). El beneficio es que ninguna política RLS necesita un caso especial, y en fase B la consolidación es un `INSERT ... SELECT` sin decidir a quién pertenece cada marca.

**1.2 · `CHECK` en lugar de `ENUM` de Postgres.**
Agregar un valor a un `ENUM` en producción es una migración; alterar un `CHECK` es un `ALTER TABLE` de segundos. Los niveles de blindaje sí son tabla (`armor_levels`) porque la lista final está pendiente de confirmar con AFYSA (EP2-04) y porque necesitan orden y etiqueta.

**1.3 · Consignación no es un estado (C1 / S7).**
`status ∈ (disponible, apartado, vendido)` gobierna la visibilidad pública. `is_consignment` es una bandera interna, excluida del `GRANT` al rol anónimo. Un vehículo en consignación se vende igual que uno propio.

**1.4 · El VIN se protege dos veces.**
La RLS filtra filas; no filtra columnas. Un `SELECT *` desde el sitio público sobre una fila visible traería el VIN. Por eso el esquema hace `REVOKE ALL ON vehicles FROM anon` y luego un `GRANT SELECT (columnas)` explícito que **no incluye** `vin`. Aunque una política quedara mal escrita, Postgres rechaza la lectura de esa columna. Es la única forma de cumplir D16 de manera verificable.

**1.5 · Los anónimos escriben por funciones, no por tablas.**
`leads` y `lead_events` reciben escritura anónima (es la única forma de medir tráfico sin cuentas), pero **no tienen política de `SELECT` para el rol anónimo**: nadie puede leer los leads de un lote desde el navegador. El efecto secundario es que PostgREST no puede devolver la fila insertada, así que el sitio público escribe llamando a `submit_lead()` y `track_event()`, que además validan el consentimiento, aplican el honeypot y deduplican las vistas (R4).

**1.6 · Los vehículos no se borran, y la base lo impide.**
Un trigger `BEFORE DELETE` lanza excepción. No es una convención del equipo: es una regla del motor. Ver §5 de este documento.

---

## 2. Diagrama de relaciones

```mermaid
erDiagram
    TENANTS ||--o{ TENANT_USERS : "cuentas (S5)"
    TENANTS ||--|| SITE_SETTINGS : "1 fila"
    TENANTS ||--o{ CATEGORIES : ""
    TENANTS ||--o{ BRANDS : ""
    TENANTS ||--o{ ARMOR_LEVELS : ""
    TENANTS ||--o{ ARMORERS : ""
    TENANTS ||--o{ VEHICLES : ""
    TENANTS ||--o{ SERVICES : ""
    TENANTS ||--o{ CONTENT_BLOCKS : ""
    TENANTS ||--o{ LEADS : ""
    TENANTS ||--o{ LEAD_EVENTS : ""
    TENANTS ||--o{ AI_CREDIT_USAGE : "saldo = suma de delta"

    BRANDS ||--o{ MODELS : ""
    BRANDS ||--o{ VEHICLES : ""
    MODELS ||--o{ VEHICLES : ""
    ARMOR_LEVELS ||--o{ VEHICLES : "filtro D15"
    ARMORERS ||--o{ VEHICLES : ""

    VEHICLES ||--o{ VEHICLE_CATEGORIES : "1 principal + n"
    CATEGORIES ||--o{ VEHICLE_CATEGORIES : ""
    VEHICLES ||--o{ VEHICLE_STATUS_HISTORY : "nunca se borra"
    VEHICLES ||--o{ VEHICLE_SLUG_HISTORY : "301 (S14)"
    VEHICLES ||--o{ MEDIA : "original + procesada"
    VEHICLES ||--o{ LEADS : ""
    VEHICLES ||--o{ LEAD_EVENTS : "page_view (D12)"
    VEHICLES ||--o{ AI_CREDIT_USAGE : ""

    SERVICES ||--o{ LEADS : "service_request (S3)"
    LEADS ||--o{ LEAD_NOTES : "acumulativas (D11)"
    LEADS ||--o{ LEAD_EVENTS : ""
    MEDIA ||--o{ AI_CREDIT_USAGE : ""
    TENANT_USERS ||--o{ VEHICLE_STATUS_HISTORY : "quién cambió"
    TENANT_USERS ||--o{ LEAD_NOTES : "autor"

    TENANTS {
        uuid id PK
        text slug UK
        text primary_domain UK
        text status "borrador|activo|suspendido"
        bool services_enabled
        int ai_credit_balance
    }
    VEHICLES {
        uuid id PK
        uuid tenant_id FK
        uuid brand_id FK
        uuid model_id FK
        smallint year
        uuid armor_level_id FK
        numeric price
        char currency "default MXN"
        bool price_on_request
        text status "disponible|apartado|vendido"
        bool is_consignment "interno C1"
        text slug UK
        text vin "INTERNO D16"
        bool flag_certified
        bool flag_lien_free
        bool flag_inspection
        bool is_published
        timestamptz reviewed_at "KPI 2"
        timestamptz draft_started_at "KPI 1"
    }
    LEADS {
        uuid id PK
        text source "inventario|servicio|contacto"
        text name
        text phone
        text email
        jsonb extra
        text status "nuevo|contactado|cerrado"
        timestamptz consent_at "LFPDPPP"
    }
    LEAD_EVENTS {
        uuid id PK
        text event_type "5 tipos §9"
        uuid vehicle_id FK "opcional"
        text session_id "dedupe 30 min"
    }
    MEDIA {
        uuid id PK
        text original_path "nunca se sobrescribe"
        text processed_path
        text display_path "lo que ve el público"
        text ai_status
        int position
    }
```

---

## 3. Las 20 tablas

| Tabla | Para qué | Origen |
|---|---|---|
| `tenants` | Un lote. En fase A, una sola fila | D3 |
| `tenant_users` | Cuentas del lote, permisos idénticos | S5, §4 |
| `platform_operators` | Nosotros. Tabla aparte: no son usuarios de ningún tenant | §4 |
| `brands` / `models` | Catálogo normalizado para el filtro D15 | S13 |
| `armor_levels` | Lista cerrada de niveles, ordenable | D15, EP2-04 |
| `armorers` | Blindadoras | §7 |
| `categories` | Eje de presentación, libre por tenant | §5 |
| `vehicles` | Todos los campos del §7 | §7 |
| `vehicle_categories` | Una categoría principal + secundarias | §5, D14 |
| `vehicle_status_history` | Memoria de estados. Sustituye al borrado | §7 |
| `vehicle_slug_history` | Slugs viejos para responder 301 | S14 |
| `media` | Original + procesada + video, con orden | §8 |
| `content_blocks` | Contenido por formularios, no page builder | §6, D4 |
| `services` | Servicios especiales, apagados por default | §5 |
| `site_settings` | WhatsApp, teléfonos, redes, horarios, logo. Cero diseño | §6, D9, D13 |
| `leads` | Contactos con datos. Mini-CRM | D6, D11 |
| `lead_notes` | Notas acumulativas con autor | D11 |
| `lead_events` | Los 5 tipos de evento del §9 | §9, D12 |
| `ai_credit_usage` | Libro mayor de créditos: grant, usage, refund | D10, D7 |

---

## 4. Políticas RLS, una línea cada una

**Tenants y usuarios**
| Política | Qué hace |
|---|---|
| `tenants_admin_read` | El admin ve su propio tenant; el operador ve todos. |
| `tenants_operator_write` | Solo el operador crea, suspende o recarga créditos. |
| `tenant_users_read` | Cada quien ve las cuentas de su lote; el operador, todas. |
| `tenant_users_self_update` | Un usuario edita su propio perfil, sin cambiarse de tenant. |
| `tenant_users_operator_write` | Solo el operador da de alta o desactiva cuentas. |
| `operators_self_read` | Un operador solo se ve a sí mismo: la lista de operadores no se enumera. |

**Catálogos**
| Política | Qué hace |
|---|---|
| `brands_admin` / `models_admin` / `armor_levels_admin` / `armorers_admin` | El admin gestiona los catálogos de su tenant y de ningún otro. |
| `brands_public` / `models_public` | El público lee marcas y modelos para construir el filtro, solo si el tenant está activo. |
| `armor_levels_public` | Igual, y solo los niveles activos. |

**Contenido del sitio**
| Política | Qué hace |
|---|---|
| `categories_admin` | El admin gestiona sus categorías. |
| `categories_public` | El público ve solo las categorías visibles de un tenant activo. |
| `content_admin` / `content_public` | El admin edita los bloques; el público lee solo los visibles. |
| `services_admin` | El admin edita sus servicios especiales. |
| `services_public` | El público ve el servicio solo si está activo **y** el módulo del tenant está encendido. |
| `settings_admin` / `settings_public` | El admin edita ajustes; el público lee los datos de contacto de un tenant activo. |

**Vehículos**
| Política | Qué hace |
|---|---|
| `vehicles_admin` | Acceso total del admin a su inventario, incluidos borradores y vendidos. |
| `vehicles_public` | El público ve solo: tenant activo **y** publicado **y** estado disponible o apartado (D14, C1). |
| `vehicle_categories_admin` / `_public` | Igual criterio para la relación con categorías. |
| `vsh_admin` | El historial de estados es exclusivo del admin: revela ventas y fechas. |
| `slug_history_public` | Los slugs viejos sí son públicos: el servidor los necesita para resolver el 301. |
| `slug_history_admin` | El admin también los consulta. |
| `media_admin` | El admin gestiona todas las fotos, incluidas las pendientes de revisión. |
| `media_public` | El público ve fotos no borradas de vehículos que ya pasan el filtro público. |

**Leads y eventos**
| Política | Qué hace |
|---|---|
| `leads_admin` | El admin ve y gestiona los leads de su lote. |
| `lead_notes_admin` | Las notas siguen al lead. |
| `lead_events_admin` | El admin lee los eventos para el dashboard; nadie los edita ni los borra. |
| `leads_anon_insert` | El anónimo puede crear un lead con estado forzado a `nuevo` y solo si el tenant está activo. **Sin política de lectura.** |
| `lead_events_anon_insert` | El anónimo puede registrar eventos; no puede leerlos. |

**Créditos**
| Política | Qué hace |
|---|---|
| `credits_read` | El admin ve su consumo; el operador ve todo. |
| `credits_usage_insert` | El admin solo puede registrar consumo (`usage`); otorgar créditos es exclusivo del operador. |

---

## 5. Por qué "nunca borrar" hace posible la vista de inventario completo

El §6 pide "vista de inventario histórico completo" y el §7 dice que los vehículos nunca se borran. Son la misma exigencia vista desde dos lados, y el esquema la sostiene con tres piezas:

1. **No hay borrado.** El trigger `vehicles_no_delete` lanza excepción ante cualquier `DELETE`, venga de la interfaz, de un script o de la consola de Supabase. La única baja posible es `status = 'vendido'`.
2. **El estado y la publicación son columnas separadas.** `status` describe la realidad comercial; `is_published` describe la presencia en el sitio. Marcar vendido pone `is_published = false` automáticamente, pero la fila sigue completa: precio de venta, fotos, historial y leads asociados. La vista del admin no filtra por `is_published`, así que ve el inventario entero; la política pública sí filtra, así que el comprador ve solo lo vendible.
3. **El historial da la línea de tiempo.** `vehicle_status_history` guarda cada transición con usuario, fecha y nota. El admin puede responder "¿cuánto tardó en venderse?" restando la primera entrada de la última, y "¿cuántas veces se cayó un apartado?" contando transiciones. Nada de eso existiría con un borrado lógico simple.

El costo es que la tabla `vehicles` crece para siempre. Con un lote de 80 unidades y una rotación de 20 al mes, son unas 240 filas al año: irrelevante. El índice `vehicles_tenant_slug_uk` y los índices parciales de publicación mantienen las consultas públicas al margen del histórico.

---

## 6. Índices y para qué sirve cada uno

**Catálogo público**
| Índice | Consulta que acelera |
|---|---|
| `vehicles_tenant_slug_uk` | Resolver una ficha por URL. Es la consulta más frecuente del sitio. |
| `categories_tenant_order_idx` (parcial: visibles) | Menú y orden del catálogo, sin tocar categorías ocultas. |
| `vehicle_categories_category_idx` | Listado de una categoría. |
| `vehicle_categories_one_primary_uk` (parcial) | Garantiza una sola categoría principal — es el destino del 301 al vender (D14). |
| `models_brand_idx` | Filtro dependiente marca → modelo (D15). |
| `media_vehicle_pos_idx` (parcial: no borradas) | Galería en orden, portada primero. |
| `vehicle_slug_history_uk` | Resolver un slug viejo y responder 301 en una sola búsqueda. |

**Dashboard de leads**
| Índice | Consulta que acelera |
|---|---|
| `lead_events_tenant_time_idx` | Totales del mes y gráfica por día. |
| `lead_events_vehicle_type_idx` | "Vehículos más vistos" y desglose por tipo de evento (D12). |
| `lead_events_dedupe_idx` (parcial: con sesión) | La verificación de deduplicación de `page_view`, que corre **en cada vista de ficha**. Sin este índice, el tracking se degrada justo cuando el sitio empieza a tener tráfico. |
| `leads_tenant_created_idx` | Tabla de leads ordenada por fecha. |
| `leads_tenant_status_idx` | Filtro por estado del mini-CRM. |
| `leads_vehicle_idx` (parcial) | Leads de una unidad, en su ficha del admin. |

**Admin**
| Índice | Consulta que acelera |
|---|---|
| `vsh_vehicle_idx` | Línea de tiempo del historial. |
| `media_review_queue_idx` (parcial: pendientes) | Cola de revisión de fotos AI (A6). |
| `ai_credit_tenant_time_idx` | Movimientos de créditos. |
| `tenant_users_tenant_idx` (parcial: activos) | Resolución de `current_tenant_id()` en cada consulta con RLS. |

Ocho de los 25 índices son parciales. No es una optimización prematura: los índices parciales aquí existen porque las consultas siempre traen la misma condición fija (visible, publicado, no borrado, pendiente), y el índice completo cargaría con el histórico entero.

---

## 7. Vistas de apoyo

| Vista | Responde |
|---|---|
| `v_vehicle_metrics` | Vistas, intenciones de contacto y leads por unidad — las tres separadas (C3 / S8). |
| `v_inventory_freshness` | Porcentaje de unidades publicadas revisadas en 7 días. **Es el KPI 2** (C2). |
| `v_publish_time` | Tiempo promedio entre inicio de captura y publicación. **Es el KPI 1**, medido por el sistema y no con cronómetro. |

Las tres usan `security_invoker = true`: heredan la RLS de quien consulta, en lugar de la del creador. Sin esa opción, una vista se convierte en una fuga silenciosa entre tenants.

---

## 8. Lo que el esquema NO resuelve y hay que resolver fuera

1. **Límite de peticiones por IP.** Postgres no ve la IP del visitante de forma confiable. El límite tiene que vivir en la capa de borde (Cloudflare o equivalente), la misma que hace el pre-rendering. El esquema aporta la deduplicación y la validación de tipos; no aporta el freno (R4).
2. **Almacenamiento de archivos.** Las rutas de `media` apuntan a Supabase Storage. Las políticas del bucket son un archivo aparte de este SQL: los originales deben ser **privados** y solo las variantes publicadas, públicas.
3. **Regeneración del sitemap y purga de caché.** Se disparan al cambiar `is_published` o `status`. Se implementan con un webhook de base de datos hacia la capa de pre-rendering (E4).
4. **Envío del aviso de lead nuevo.** Es una Edge Function suscrita a inserciones en `leads` (EP4-08).

---

## 9. Verificación mínima antes de dar el schema por bueno

Ejecuta esto en un proyecto limpio y confirma cada resultado:

1. `DELETE FROM vehicles WHERE id = ...` → **debe fallar** con el mensaje del §7.
2. Como usuario anónimo, `SELECT vin FROM vehicles` → **debe fallar** por permiso de columna, no solo devolver vacío.
3. Como usuario anónimo, `SELECT * FROM leads` → **cero filas**, incluso recién insertado uno propio.
4. Con el tenant en `suspendido`, cualquier lectura pública → **cero filas**.
5. Cambiar `status` a `vendido` → `is_published` pasa a false, `is_featured` a false, `sold_at` se llena y aparece una fila en `vehicle_status_history`.
6. Insertar un `usage` de créditos mayor al saldo → **debe fallar** con "Créditos insuficientes".
7. Llamar dos veces a `track_event('page_view')` con la misma sesión y vehículo → **un solo registro**.
8. Insertar un lead sin teléfono ni correo → **debe fallar** por `leads_contact_rule`.
9. Marcar un vehículo como blindado sin nivel → **debe fallar** por `vehicles_armor_rule`.
10. Con dos tenants, un admin del tenant A consultando cualquier tabla → **nada del tenant B**.

Si los diez pasan, la RLS está bien. Si el 2, el 3 o el 10 fallan, no se avanza a E4.

---

## Qué debes validar antes de E4

1. **La lista final de niveles de blindaje** (`armor_levels`). Hoy es una propuesta. [ ]
2. **La lista de tipos de vehículo** (`vehicle_type`): auto, camioneta, pickup, clásico, lancha, moto, otro. ¿Cubre el inventario real de AFYSA? [ ]
3. **Los campos del formulario de blindaje** que van en `services.form_fields` (S3): ¿se agregan presupuesto y plazo? [ ]
4. **Un vehículo puede estar en varias categorías** con una principal. ¿O AFYSA prefiere una sola categoría por unidad? [ ]
5. **`whatsapp_override` por vehículo existe sin interfaz** (D13). Confirmado que así se queda en MVP. [ ]
6. **Papelera de 30 días para fotos** (`media.deleted_at`). ¿30 días es razonable o el cliente quiere borrado inmediato? [ ]
7. **Los diez puntos de verificación de §9**, ejecutados en un proyecto real. [ ]
