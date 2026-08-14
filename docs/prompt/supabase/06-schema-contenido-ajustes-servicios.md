# Supabase 06 · Contenido, ajustes del sitio y servicios especiales

**Herramienta:** Claude Code + Supabase MCP
**Historias:** EP1-06 (ajustes del sitio), EP1-07 (identidad: logo/favicon, vía columnas de `site_settings` + Storage), EP1-08 (activar módulo de servicios), EP1-10 (aviso de privacidad por tenant), EP3-11 (servicio especial: Solicitud de blindaje, vía `services.form_fields`)
**Depende de:** `supabase/02` (tenants).
**Bloquea:** `lovable/02` (ajustes/identidad admin), `lovable/08` (página pública de servicio y de privacidad).

---

## Contexto para pegar en Claude Code

```
Adjunto E3-schema.sql (sección 7) y E1-epica-1-plataforma-base.md +
E1-epica-3-sitio-publico-seo.md (EP3-11). Vamos a crear content_blocks,
services y site_settings: la capa de "contenido editable por
formularios, nunca un page builder" que sostiene D4/D9.
```

## Prompt

```
Usando el Supabase MCP, en una nueva migración:

1. Crea content_blocks exactamente como en la sección 7 de
   E3-schema.sql: page restringido a ('home','about','contact',
   'privacy','catalog'), block_key fijo por plantilla (D4/D9 — esto NO
   es un page builder, así que no agregues una tabla de "layouts" ni de
   "componentes arbitrarios"), content en jsonb, is_visible, y el índice
   único content_blocks_uk.
2. Crea services con su slug único por tenant, is_active (apagado por
   default, EP1-08), content jsonb, form_fields jsonb (los campos de
   S3: nombre, teléfono/WhatsApp, correo, marca/modelo/año del
   vehículo, nivel deseado, comentarios — precárgalos como el default
   de form_fields para el servicio "Solicitud de blindaje" de AFYSA, y
   deja una nota de que EP4-05 pide confirmar con AFYSA si se agregan
   presupuesto y plazo), seo_title, seo_description.
3. Crea site_settings como tabla de una sola fila por tenant
   (tenant_id como primary key, no un id separado): whatsapp_number
   con el CHECK de formato E.164, phones, contact_emails (destinatarios
   de aviso de lead nuevo, EP4-08), address, latitude/longitude,
   business_hours jsonb, social_links jsonb, logo_light_url,
   logo_dark_url, favicon_url (S10 — identidad, no diseño, EP1-07),
   seo_title, seo_description, admin_login_path (D4: la ruta de login
   no obvia se define por tenant, no hardcodeada), privacy_updated_at.
4. Al crear el tenant de AFYSA (ya existente desde supabase/02), inserta
   la fila correspondiente en site_settings con valores vacíos pero
   estructuralmente válidos — EP1-01 exige que esta fila exista desde
   el alta del tenant, no que se cree después bajo demanda.
5. Habilita RLS y crea las políticas de la sección 11.6:
   content_admin/_public, services_admin/_public (el público solo ve un
   servicio activo SI ADEMÁS tenants.services_enabled es true — dos
   condiciones, no una), settings_admin/_public.
6. Añade el trigger site_settings_touch y services_touch para
   updated_at (ya están listados en la sección 10.5 de E3-schema.sql,
   confírmalos aquí si no se crearon antes).
7. Deja resuelto (o documentado como pendiente explícito, no lo
   inventes) el criterio de EP1-01 que quedó pendiente en
   supabase/02: "un tenant pasa de borrador a activo solo si tiene ≥1
   categoría, ≥1 vehículo publicado, WhatsApp y teléfono cargados".
   Con site_settings ya existiendo, puedes escribir una función
   `public.tenant_activation_checklist(p_tenant uuid)` que devuelva
   qué falta (booleanos o un jsonb), para que Lovable la consuma en
   EP1-01 y muestre "qué falta" sin reimplementar la regla en el
   frontend.
```

## Qué NO hacer

- No modeles `content_blocks` como un editor de bloques libre con tipos arbitrarios — `block_key` debe seguir siendo fijo por plantilla, es la diferencia entre "formulario por sección" y "page builder" que D4/D9 prohíben.
- No dupliques la regla de activación de tenant en SQL y en el frontend de forma independiente — si la escribes como función (`tenant_activation_checklist`), que sea la única fuente de verdad y Lovable solo la llame.
- No agregues campos de diseño (color, tipografía) a `site_settings` "ya que estamos" — D9 es explícito: eso vive en código, nunca en una tabla editable por el admin.

## Criterio de terminado

- Las 3 tablas existen con sus políticas RLS, y `site_settings` tiene ya la fila de AFYSA creada con `tenant_id` correcto.
- `services.form_fields` de AFYSA trae precargados los campos de S3.
- La función (o el mecanismo equivalente) que resuelve "qué le falta al tenant para pasar a activo" existe y fue probada contra el tenant AFYSA en su estado actual.
