# Lovable 08 · Servicio especial, Nosotros, Contacto, privacidad, errores, performance

**Herramienta:** Lovable (chat)
**Historias:** EP3-11 (página de servicio especial: Solicitud de blindaje), EP3-12 (Nosotros y Contacto), EP3-13 (aviso de privacidad público), EP3-14 (errores y estados vacíos), EP3-15 (rendimiento móvil)
**Depende de:** `lovable/06` (estructura del sitio), `supabase/06` (services, content_blocks, site_settings).
**Bloquea:** `lovable/09` (el formulario de blindaje y el de contacto general se conectan al tracking ahí).

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-3-sitio-publico-seo.md (EP3-11 a EP3-15) y
E2-prediseno-interfaz.md (P4 a P8) + E2-wireframes.html. La página de
blindaje es el servicio CORE de AFYSA — debe rankear por sí sola, no
como una sección secundaria de la home.
```

## Prompt

```
**Solicitud de blindaje (EP3-11, P4)** — solo si
`tenants.services_enabled` es true:
1. URL dedicada `/{slug-servicio}`, NO un ancla dentro de la home.
2. Hero propio con `h1` del servicio.
3. Qué es y por qué importa — editable (services.content).
4. Niveles de blindaje: tarjetas comparativas (contra qué protege, uso
   típico) — contenido editable.
5. Proceso: pasos numerados (aquí sí codifica una secuencia real).
6. Galería de trabajos.
7. Formulario (S3, campos de `services.form_fields`): nombre, teléfono/
   WhatsApp, correo, marca/modelo/año del vehículo a blindar, nivel
   deseado (lista), comentarios, checkbox de consentimiento con enlace
   al aviso de privacidad. Validaciones: nombre ≥3 caracteres, teléfono
   formato mexicano 10 dígitos o E.164, correo válido, año entre 1990 y
   el actual+1, consentimiento obligatorio. Errores debajo del campo,
   en texto, no solo en color. Deja el envío conectado a un placeholder
   por ahora — la llamada real a `submit_lead` se conecta en
   `lovable/09`; no dupliques la función RPC aquí.
8. Preguntas frecuentes en acordeón.
9. Contacto directo.
10. Éxito: el formulario se sustituye por una confirmación con tiempo
    de respuesta esperado y botón de WhatsApp alterno.
11. Metadatos, JSON-LD de `Service`, y entrada en el sitemap propios
    (coordina con lovable/07).
12. Enlazada desde el menú principal SOLO si el módulo está activo.

**Nosotros (EP3-12, P5)**: encabezado, texto en bloques libres editable
(sin plantilla rígida — es la página que más varía entre lotes),
imágenes, datos de la empresa (años de operación, unidades vendidas —
editables), llamado a inventario.

**Contacto (EP3-12, P6)**: mapa con carga DIFERIDA (no debe penalizar
rendimiento), dirección, teléfonos, WhatsApp, horarios por día con el
día actual resaltado, formulario general (nombre, teléfono, correo,
mensaje, consentimiento — mismo criterio de conexión a `submit_lead`
que el de blindaje, se conecta en lovable/09). En móvil el mapa va
DESPUÉS de los datos, no antes. Horarios también como JSON-LD
`openingHours`.

**Aviso de privacidad público (EP3-13, P7)**: documento de una columna,
ancho de lectura máximo 70 caracteres, índice de secciones anclado en
escritorio, fecha de última actualización visible arriba. Contenido
viene de la plantilla editable de `lovable/02` (EP1-10). Enlazada desde
el footer y desde CADA formulario del sitio.

**Errores y estados vacíos (EP3-14, P8)**:
- 404: `h1` "Esta página no existe", buscador, lista de categorías,
  últimos 4 vehículos publicados, botón a la home.
- Categoría sin unidades: mensaje + enlace a otras categorías, nunca
  una página en blanco.
- Todos los estados vacíos del sitio ofrecen una acción; ninguno es un
  callejón sin salida.

**Rendimiento móvil (EP3-15)**:
- LCP < 2.5s en 4G simulada sobre la ficha de vehículo.
- Imágenes WEBP con `srcset` responsivo, carga diferida en todo menos
  la portada.
- CLS < 0.1: las imágenes reservan su espacio antes de cargar.
- Fuentes con `font-display: swap`.
- Objetivo Lighthouse móvil ≥ 85 en rendimiento y 100 en SEO — corre
  Lighthouse sobre la ficha de vehículo y sobre el catálogo, y reporta
  los números reales, no una estimación.
```

## Qué NO hacer

- No conviertas "Nosotros" en un editor de bloques con tipos de componente arbitrarios — sigue siendo texto libre estructurado por `content_blocks`, no un page builder (D4/D9).
- No cargues el mapa de Contacto de forma síncrona en el primer render — la carga diferida es un requisito explícito, no una optimización opcional.
- No dejes ningún estado vacío del sitio sin una acción concreta (enlace o botón) — "ninguno es un callejón sin salida" es literal en EP3-14.
- No reportes el objetivo de Lighthouse como cumplido sin haber corrido la auditoría real sobre la ficha y el catálogo con datos de producción (no con datos de ejemplo triviales que no reflejan el peso real de las fotos).

## Criterio de terminado

- La página de Solicitud de blindaje existe con URL propia, es navegable desde el menú solo si el módulo está activo, y su formulario valida según las reglas de S3.
- Nosotros y Contacto están completos, con el mapa cargando de forma diferida y verificablemente después de los datos en móvil.
- El aviso de privacidad es accesible desde el footer y desde todos los formularios del sitio (blindaje, contacto general — verifica ambos).
- La auditoría Lighthouse real sobre la ficha y el catálogo se ejecutó y sus números están documentados, con un plan de ajuste si no alcanzan 85/100.
