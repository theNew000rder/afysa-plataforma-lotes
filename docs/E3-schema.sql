-- =====================================================================
-- E3 · Esquema Supabase — Plataforma white-label de lotes de seminuevos
-- Versión 1.0 · 11 de agosto de 2026 · Piloto AFYSA
-- Documento Maestro v3. Ejecutar completo en un proyecto Supabase nuevo.
-- Requiere: extensiones pgcrypto y unaccent.
-- =====================================================================

create extension if not exists pgcrypto;
create extension if not exists unaccent;

-- ---------------------------------------------------------------------
-- 0 · Convenciones
--   · Todas las tablas de negocio llevan tenant_id NOT NULL (D3).
--   · No se usan tipos ENUM de Postgres: se usan CHECK contra listas
--     cerradas, porque agregar un valor a un ENUM en producción es más
--     costoso que alterar un CHECK.
--   · Los vehículos NUNCA se borran (§7): hay un trigger que lo impide.
--   · El VIN se excluye del público con GRANT a nivel de columna, no
--     solo con RLS (D16).
-- ---------------------------------------------------------------------


-- =====================================================================
-- 1 · TENANTS Y USUARIOS
-- =====================================================================

create table public.tenants (
  id                uuid primary key default gen_random_uuid(),
  slug              text not null unique check (slug ~ '^[a-z0-9-]{2,40}$'),
  name              text not null,
  primary_domain    text unique,
  status            text not null default 'borrador'
                      check (status in ('borrador','activo','suspendido')),
  services_enabled  boolean not null default false,   -- módulo de servicios (EP1-08)
  ai_credit_balance integer not null default 0 check (ai_credit_balance >= 0),
  low_credit_threshold integer not null default 50,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
comment on table  public.tenants is 'Un lote = un tenant. En fase A habrá una sola fila por proyecto (D3).';
comment on column public.tenants.status is 'borrador: no sirve sitio público. suspendido: sitio responde 503 (EP1-02).';

-- Perfil de usuario ligado a auth.users. Un usuario pertenece a un tenant (S5).
create table public.tenant_users (
  id          uuid primary key references auth.users(id) on delete cascade,
  tenant_id   uuid not null references public.tenants(id) on delete restrict,
  full_name   text,
  email       text not null,
  role        text not null default 'admin' check (role in ('admin')),
  is_active   boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
comment on column public.tenant_users.role is
  'Un solo valor válido en MVP. La columna existe hoy para que fase B agregue roles sin migrar (§4, §11).';
create index tenant_users_tenant_idx on public.tenant_users(tenant_id) where is_active;

-- Operadores de plataforma. Tabla aparte a propósito: no son usuarios de ningún tenant.
create table public.platform_operators (
  id         uuid primary key references auth.users(id) on delete cascade,
  email      text not null,
  created_at timestamptz not null default now()
);


-- =====================================================================
-- 2 · FUNCIONES AUXILIARES (base de toda la RLS)
-- =====================================================================

-- STABLE + SECURITY DEFINER: se evalúa una vez por consulta y puede leer
-- tenant_users sin quedar atrapada en la propia RLS de esa tabla.
create or replace function public.current_tenant_id()
returns uuid
language sql stable security definer set search_path = public
as $$
  select tenant_id from public.tenant_users
  where id = auth.uid() and is_active
  limit 1;
$$;

create or replace function public.is_platform_operator()
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.platform_operators where id = auth.uid());
$$;

-- ¿El tenant sirve sitio público ahora mismo?
create or replace function public.tenant_is_live(p_tenant uuid)
returns boolean
language sql stable security definer set search_path = public
as $$
  select exists (select 1 from public.tenants where id = p_tenant and status = 'activo');
$$;

-- Slugs limpios: sin acentos, sin mayúsculas, sin caracteres raros (EP3-04).
-- STABLE, no IMMUTABLE: unaccent() no es immutable. Declararla immutable
-- rompería cualquier índice de expresión construido sobre ella.
create or replace function public.slugify(p_text text)
returns text language sql stable as $$
  select trim(both '-' from
    regexp_replace(
      regexp_replace(lower(unaccent(coalesce(p_text,''))), '[^a-z0-9]+', '-', 'g'),
      '-{2,}', '-', 'g'));
$$;

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;


-- =====================================================================
-- 3 · CATÁLOGOS NORMALIZADOS (S13)
-- Llevan tenant_id por consistencia con D3, aunque su contenido sea
-- casi idéntico entre tenants. Sin esto, el filtro D15 se ensucia.
-- =====================================================================

create table public.brands (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  name       text not null,
  slug       text not null,
  created_at timestamptz not null default now()
);
create unique index brands_tenant_slug_uk on public.brands(tenant_id, slug);

create table public.models (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  brand_id   uuid not null references public.brands(id) on delete restrict,
  name       text not null,
  slug       text not null,
  created_at timestamptz not null default now()
);
create unique index models_tenant_brand_slug_uk on public.models(tenant_id, brand_id, slug);
create index models_brand_idx on public.models(brand_id);

create table public.armor_levels (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  code       text not null,             -- III, IIIA, IV, V, VR4, VR6, VR7, VR9
  label      text not null,
  sort_order integer not null default 0,
  is_active  boolean not null default true
);
create unique index armor_levels_tenant_code_uk on public.armor_levels(tenant_id, code);
comment on table public.armor_levels is
  'Lista cerrada que alimenta el filtro D15. Lista final pendiente de confirmar con AFYSA (EP2-04).';

create table public.armorers (            -- blindadoras
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  name       text not null,
  slug       text not null
);
create unique index armorers_tenant_slug_uk on public.armorers(tenant_id, slug);


-- =====================================================================
-- 4 · CATEGORÍAS (eje de presentación, §5)
-- =====================================================================

create table public.categories (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  name        text not null,
  slug        text not null,
  description text,
  image_url   text,
  sort_order  integer not null default 0,
  is_visible  boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create unique index categories_tenant_slug_uk on public.categories(tenant_id, slug);
create index categories_tenant_order_idx on public.categories(tenant_id, sort_order) where is_visible;
create trigger categories_touch before update on public.categories
  for each row execute function public.touch_updated_at();
comment on table public.categories is
  'Categorías de presentación, libres por tenant. Los ejes normalizados (tipo y nivel de blindaje) viven en vehicles.';


-- =====================================================================
-- 5 · VEHÍCULOS (§7)
-- =====================================================================

create table public.vehicles (
  id                  uuid primary key default gen_random_uuid(),
  tenant_id           uuid not null references public.tenants(id) on delete cascade,

  -- Identificación
  brand_id            uuid not null references public.brands(id) on delete restrict,
  model_id            uuid not null references public.models(id) on delete restrict,
  trim_name           text,                       -- versión, texto libre a propósito
  year                smallint not null check (year between 1950 and 2100),
  color_exterior      text,
  color_interior      text,
  vehicle_type        text check (vehicle_type in
                        ('auto','camioneta','pickup','clasico','lancha','moto','otro')),

  -- Mecánica
  mileage_km          integer check (mileage_km between 0 and 999999),
  transmission        text check (transmission in ('automatica','manual','otra')),
  fuel_type           text check (fuel_type in ('gasolina','diesel','hibrido','electrico','otro')),
  engine              text,
  drivetrain          text check (drivetrain in ('4x2','4x4','awd','otro')),

  -- Blindaje (atributo normalizado, §5)
  is_armored          boolean not null default false,
  armor_level_id      uuid references public.armor_levels(id) on delete restrict,
  armorer_id          uuid references public.armorers(id) on delete restrict,
  armor_origin        text check (armor_origin in ('planta','post_venta')),
  has_armor_certificate boolean not null default false,
  armor_certifier     text,

  -- Comercial
  price               numeric(12,2) check (price is null or price > 0),
  currency            char(3) not null default 'MXN',
  price_on_request    boolean not null default false,
  status              text not null default 'disponible'
                        check (status in ('disponible','apartado','vendido')),
  is_consignment      boolean not null default false,   -- C1/S7: interno, nunca público
  is_featured         boolean not null default false,
  whatsapp_override   text,                              -- D13: existe, sin UI en MVP

  -- Contenido
  slug                text not null,
  description         text,
  highlights          text[] not null default '{}',
  video_url           text,

  -- Legal y confianza (D16)
  vin                 text,                              -- INTERNO. Nunca público.
  flag_certified      boolean not null default false,
  flag_lien_free      boolean not null default false,
  flag_inspection     boolean not null default false,

  -- Publicación y frescura
  is_published        boolean not null default false,
  published_at        timestamptz,
  sold_at             timestamptz,
  reviewed_at         timestamptz,                       -- C2 / KPI 2
  reviewed_by         uuid references public.tenant_users(id),
  draft_started_at    timestamptz not null default now(),-- KPI 1
  created_by          uuid references public.tenant_users(id),
  updated_by          uuid references public.tenant_users(id),
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),

  -- Reglas de coherencia aplicadas en la base, no solo en la interfaz
  constraint vehicles_price_rule check (price_on_request or price is not null or not is_published),
  constraint vehicles_armor_rule check (
    (is_armored and armor_level_id is not null) or (not is_armored and armor_level_id is null)),
  constraint vehicles_sold_rule check (status <> 'vendido' or sold_at is not null)
);

create unique index vehicles_tenant_slug_uk on public.vehicles(tenant_id, slug);
comment on column public.vehicles.vin is
  'Uso interno (D16). Excluido del GRANT de columnas al rol anon: no puede salir por PostgREST ni por RLS mal escrita.';
comment on column public.vehicles.is_consignment is
  'C1/S7: consignación es régimen de propiedad, no estado de disponibilidad. Nunca visible en público.';
comment on column public.vehicles.draft_started_at is
  'Marca el inicio de captura. Con published_at permite medir el KPI 1 sin cronómetro manual.';

-- Historial de slugs para no perder posicionamiento (S14 / EP3-04)
create table public.vehicle_slug_history (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  vehicle_id  uuid not null references public.vehicles(id) on delete cascade,
  old_slug    text not null,
  created_at  timestamptz not null default now()
);
create unique index vehicle_slug_history_uk on public.vehicle_slug_history(tenant_id, old_slug);

-- Relación con categorías: una principal + secundarias (§5)
create table public.vehicle_categories (
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  vehicle_id  uuid not null references public.vehicles(id) on delete cascade,
  category_id uuid not null references public.categories(id) on delete restrict,
  is_primary  boolean not null default false,
  primary key (vehicle_id, category_id)
);
create unique index vehicle_categories_one_primary_uk
  on public.vehicle_categories(vehicle_id) where is_primary;
create index vehicle_categories_category_idx on public.vehicle_categories(category_id);
comment on index public.vehicle_categories_one_primary_uk is
  'Garantiza una sola categoría principal: es el destino del 301 al marcar vendido (D14).';

-- Historial de estados. Los vehículos no se borran; esto es su memoria (§7).
create table public.vehicle_status_history (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants(id) on delete cascade,
  vehicle_id   uuid not null references public.vehicles(id) on delete cascade,
  from_status  text,
  to_status    text not null,
  note         text,
  changed_by   uuid references public.tenant_users(id),
  changed_at   timestamptz not null default now()
);
create index vsh_vehicle_idx on public.vehicle_status_history(vehicle_id, changed_at desc);


-- =====================================================================
-- 6 · MEDIA (originales + procesadas, §8)
-- =====================================================================

create table public.media (
  id             uuid primary key default gen_random_uuid(),
  tenant_id      uuid not null references public.tenants(id) on delete cascade,
  vehicle_id     uuid references public.vehicles(id) on delete cascade,
  kind           text not null check (kind in ('image','video')),
  original_path  text not null,          -- NUNCA se sobrescribe (EP5-04)
  processed_path text,
  display_path   text,                   -- la que se publica: original o procesada
  ai_status      text not null default 'none'
                   check (ai_status in ('none','processing','pending_review','approved','rejected')),
  ai_operations  text[] not null default '{}',   -- enhance, background, plate_blur
  ai_reject_reason text check (ai_reject_reason in ('altered_vehicle','poor_quality')),
  alt_text       text,
  position       integer not null default 0,
  width          integer,
  height         integer,
  bytes          bigint,
  deleted_at     timestamptz,            -- papelera de 30 días (EP2-07)
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);
create index media_vehicle_pos_idx on public.media(vehicle_id, position) where deleted_at is null;
create index media_review_queue_idx on public.media(tenant_id, ai_status)
  where ai_status = 'pending_review';
comment on column public.media.display_path is
  'Fuente de verdad de lo que ve el público. Volver al original = display_path := original_path, sin costo (EP5-04).';


-- =====================================================================
-- 7 · CONTENIDO, SERVICIOS Y AJUSTES
-- =====================================================================

create table public.content_blocks (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  page       text not null check (page in ('home','about','contact','privacy','catalog')),
  block_key  text not null,
  content    jsonb not null default '{}'::jsonb,
  position   integer not null default 0,
  is_visible boolean not null default true,
  updated_at timestamptz not null default now()
);
create unique index content_blocks_uk on public.content_blocks(tenant_id, page, block_key);
comment on table public.content_blocks is
  'Contenido editable por formularios (§6). No es un page builder: block_key es fijo por plantilla (D4/D9).';

create table public.services (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  slug        text not null,
  name        text not null,
  is_active   boolean not null default false,
  content     jsonb not null default '{}'::jsonb,
  form_fields jsonb not null default '[]'::jsonb,   -- campos de S3
  seo_title   text,
  seo_description text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create unique index services_tenant_slug_uk on public.services(tenant_id, slug);

create table public.site_settings (
  tenant_id        uuid primary key references public.tenants(id) on delete cascade,
  whatsapp_number  text check (whatsapp_number is null or whatsapp_number ~ '^\+[1-9][0-9]{7,14}$'),
  phones           text[] not null default '{}',
  contact_emails   text[] not null default '{}',    -- avisos de lead nuevo (EP4-08)
  address          text,
  latitude         numeric(9,6),
  longitude        numeric(9,6),
  business_hours   jsonb not null default '{}'::jsonb,
  social_links     jsonb not null default '{}'::jsonb,
  logo_light_url   text,                            -- S10: identidad, no diseño
  logo_dark_url    text,
  favicon_url      text,
  seo_title        text,
  seo_description  text,
  admin_login_path text,                            -- D4
  privacy_updated_at timestamptz,
  updated_at       timestamptz not null default now()
);
comment on table public.site_settings is
  'Una fila por tenant. NO contiene colores, tipografías ni layout (D9).';


-- =====================================================================
-- 8 · LEADS Y EVENTOS (§9, D6, D11, D12)
-- =====================================================================

create table public.leads (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  vehicle_id  uuid references public.vehicles(id) on delete set null,
  service_id  uuid references public.services(id) on delete set null,
  source      text not null check (source in ('inventario','servicio','contacto')),
  name        text not null check (length(name) between 2 and 120),
  phone       text check (phone is null or length(phone) between 7 and 20),
  email       text check (email is null or length(email) <= 160),
  message     text check (message is null or length(message) <= 2000),
  extra       jsonb not null default '{}'::jsonb,   -- campos del servicio, estructurados
  status      text not null default 'nuevo' check (status in ('nuevo','contactado','cerrado')),
  consent_at  timestamptz not null default now(),   -- LFPDPPP (S6)
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  constraint leads_contact_rule check (phone is not null or email is not null)
);
create index leads_tenant_created_idx on public.leads(tenant_id, created_at desc);
create index leads_tenant_status_idx  on public.leads(tenant_id, status, created_at desc);
create index leads_vehicle_idx        on public.leads(vehicle_id) where vehicle_id is not null;
comment on constraint leads_contact_rule on public.leads is
  'S8: un lead SIN datos de contacto no es un lead. Los clics viven en lead_events.';

create table public.lead_notes (
  id         uuid primary key default gen_random_uuid(),
  tenant_id  uuid not null references public.tenants(id) on delete cascade,
  lead_id    uuid not null references public.leads(id) on delete cascade,
  body       text not null check (length(body) between 1 and 4000),
  author_id  uuid references public.tenant_users(id),
  created_at timestamptz not null default now()
);
create index lead_notes_lead_idx on public.lead_notes(lead_id, created_at desc);
comment on table public.lead_notes is 'Notas acumulativas, nunca se sobrescriben (D11 / EP4-07).';

create table public.lead_events (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  vehicle_id  uuid references public.vehicles(id) on delete set null,
  service_id  uuid references public.services(id) on delete set null,
  lead_id     uuid references public.leads(id) on delete set null,
  event_type  text not null check (event_type in
                ('page_view','whatsapp_click','phone_click','form_submit','service_request')),
  session_id  text check (session_id is null or length(session_id) <= 64),
  referrer    text check (referrer is null or length(referrer) <= 500),
  path        text check (path is null or length(path) <= 300),
  created_at  timestamptz not null default now()
);
create index lead_events_tenant_time_idx on public.lead_events(tenant_id, created_at desc);
create index lead_events_vehicle_type_idx
  on public.lead_events(tenant_id, vehicle_id, event_type, created_at desc)
  where vehicle_id is not null;
-- Soporta la deduplicación de page_view por sesión en ventana de 30 min (R4).
create index lead_events_dedupe_idx
  on public.lead_events(tenant_id, session_id, vehicle_id, event_type, created_at desc)
  where session_id is not null;


-- =====================================================================
-- 9 · CRÉDITOS AI (D10)
-- Libro mayor con movimientos firmados. El saldo de tenants es un caché
-- que el trigger mantiene; el libro es la fuente de verdad.
-- =====================================================================

create table public.ai_credit_usage (
  id          uuid primary key default gen_random_uuid(),
  tenant_id   uuid not null references public.tenants(id) on delete cascade,
  vehicle_id  uuid references public.vehicles(id) on delete set null,
  media_id    uuid references public.media(id) on delete set null,
  kind        text not null check (kind in ('grant','usage','refund')),
  operation   text check (operation in
                ('photo_enhance','background_replace','plate_blur','slideshow','generative_clip')),
  delta       integer not null check (delta <> 0),   -- negativo en usage, positivo en grant/refund
  reason      text,
  created_by  uuid references public.tenant_users(id),
  created_at  timestamptz not null default now(),
  constraint ai_credit_sign_rule check (
    (kind = 'usage' and delta < 0) or (kind in ('grant','refund') and delta > 0))
);
create index ai_credit_tenant_time_idx on public.ai_credit_usage(tenant_id, created_at desc);
comment on table public.ai_credit_usage is
  'Las reposiciones por rechazo (S9 / D7) se registran como refund con su motivo, nunca como ajuste silencioso del saldo.';


-- =====================================================================
-- 10 · TRIGGERS
-- =====================================================================

-- 10.1 Los vehículos nunca se borran (§7)
create or replace function public.block_vehicle_delete()
returns trigger language plpgsql as $$
begin
  raise exception 'Los vehículos no se eliminan. Cambia su estado a "vendido" (§7 / D14).';
end $$;
create trigger vehicles_no_delete before delete on public.vehicles
  for each row execute function public.block_vehicle_delete();

-- 10.2 Historial de estado automático + fechas derivadas.
-- Va en DOS triggers a propósito: en BEFORE INSERT la fila del vehículo
-- todavía no existe, así que insertar el historial ahí violaría el FK.
create or replace function public.log_vehicle_status_insert()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.vehicle_status_history(tenant_id, vehicle_id, from_status, to_status, changed_by)
  values (new.tenant_id, new.id, null, new.status, new.created_by);
  return null;
end $$;
create trigger vehicles_status_log_ins
  after insert on public.vehicles
  for each row execute function public.log_vehicle_status_insert();

create or replace function public.log_vehicle_status_update()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    insert into public.vehicle_status_history(tenant_id, vehicle_id, from_status, to_status, changed_by)
    values (new.tenant_id, new.id, old.status, new.status, new.updated_by);

    if new.status = 'vendido' then
      new.sold_at      := coalesce(new.sold_at, now());
      new.is_published := false;      -- sale del sitio y del sitemap (D14)
      new.is_featured  := false;      -- pierde el destacado (EP2-08)
    end if;
    -- Un cambio de estado es una revisión efectiva (EP2-12)
    new.reviewed_at := now();
  end if;

  if new.is_published and not old.is_published then
    new.published_at := coalesce(new.published_at, now());
    new.reviewed_at  := now();
  end if;

  return new;
end $$;
create trigger vehicles_status_log_upd
  before update on public.vehicles
  for each row execute function public.log_vehicle_status_update();

-- 10.3 Conservar el slug anterior para responder 301 (S14)
create or replace function public.keep_old_slug()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.slug is distinct from old.slug then
    insert into public.vehicle_slug_history(tenant_id, vehicle_id, old_slug)
    values (old.tenant_id, old.id, old.slug)
    on conflict do nothing;
  end if;
  return new;
end $$;
create trigger vehicles_slug_history after update on public.vehicles
  for each row execute function public.keep_old_slug();

-- 10.4 Saldo de créditos consistente y no negativo
create or replace function public.apply_credit_delta()
returns trigger language plpgsql security definer set search_path = public as $$
declare v_balance integer;
begin
  update public.tenants
     set ai_credit_balance = ai_credit_balance + new.delta
   where id = new.tenant_id
  returning ai_credit_balance into v_balance;

  if v_balance < 0 then
    raise exception 'Créditos insuficientes para esta operación (D10).';
  end if;
  return new;
end $$;
create trigger ai_credit_apply after insert on public.ai_credit_usage
  for each row execute function public.apply_credit_delta();

-- 10.5 updated_at en las tablas que se editan seguido
create trigger vehicles_touch       before update on public.vehicles       for each row execute function public.touch_updated_at();
create trigger media_touch          before update on public.media          for each row execute function public.touch_updated_at();
create trigger leads_touch          before update on public.leads          for each row execute function public.touch_updated_at();
create trigger services_touch       before update on public.services       for each row execute function public.touch_updated_at();
create trigger site_settings_touch  before update on public.site_settings  for each row execute function public.touch_updated_at();
create trigger tenants_touch        before update on public.tenants        for each row execute function public.touch_updated_at();


-- =====================================================================
-- 11 · RLS
-- Se activa en TODAS las tablas, incluso con un solo tenant en fase A.
-- =====================================================================

alter table public.tenants               enable row level security;
alter table public.tenant_users          enable row level security;
alter table public.platform_operators    enable row level security;
alter table public.brands                enable row level security;
alter table public.models                enable row level security;
alter table public.armor_levels          enable row level security;
alter table public.armorers              enable row level security;
alter table public.categories            enable row level security;
alter table public.vehicles              enable row level security;
alter table public.vehicle_categories    enable row level security;
alter table public.vehicle_status_history enable row level security;
alter table public.vehicle_slug_history  enable row level security;
alter table public.media                 enable row level security;
alter table public.content_blocks        enable row level security;
alter table public.services              enable row level security;
alter table public.site_settings         enable row level security;
alter table public.leads                 enable row level security;
alter table public.lead_notes            enable row level security;
alter table public.lead_events           enable row level security;
alter table public.ai_credit_usage       enable row level security;

-- ---- 11.1 Tenants y usuarios -----------------------------------------
create policy tenants_admin_read on public.tenants for select to authenticated
  using (id = public.current_tenant_id() or public.is_platform_operator());
create policy tenants_operator_write on public.tenants for all to authenticated
  using (public.is_platform_operator()) with check (public.is_platform_operator());

create policy tenant_users_read on public.tenant_users for select to authenticated
  using (tenant_id = public.current_tenant_id() or public.is_platform_operator());
create policy tenant_users_self_update on public.tenant_users for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid() and tenant_id = public.current_tenant_id());
create policy tenant_users_operator_write on public.tenant_users for all to authenticated
  using (public.is_platform_operator()) with check (public.is_platform_operator());

create policy operators_self_read on public.platform_operators for select to authenticated
  using (id = auth.uid());

-- ---- 11.2 Catálogos: el admin gobierna los suyos ---------------------
create policy brands_admin on public.brands for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy models_admin on public.models for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy armor_levels_admin on public.armor_levels for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy armorers_admin on public.armorers for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());

-- Público: solo lectura, y solo si el tenant está activo.
create policy brands_public on public.brands for select to anon
  using (public.tenant_is_live(tenant_id));
create policy models_public on public.models for select to anon
  using (public.tenant_is_live(tenant_id));
create policy armor_levels_public on public.armor_levels for select to anon
  using (public.tenant_is_live(tenant_id) and is_active);

-- ---- 11.3 Categorías --------------------------------------------------
create policy categories_admin on public.categories for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy categories_public on public.categories for select to anon
  using (public.tenant_is_live(tenant_id) and is_visible);

-- ---- 11.4 Vehículos ---------------------------------------------------
create policy vehicles_admin on public.vehicles for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());

-- Regla pública, textual: publicado, no vendido, tenant activo (D14 + C1/S7).
create policy vehicles_public on public.vehicles for select to anon
  using (
    public.tenant_is_live(tenant_id)
    and is_published
    and status in ('disponible','apartado')
  );

create policy vehicle_categories_admin on public.vehicle_categories for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy vehicle_categories_public on public.vehicle_categories for select to anon
  using (public.tenant_is_live(tenant_id)
         and exists (select 1 from public.vehicles v
                     where v.id = vehicle_id and v.is_published
                       and v.status in ('disponible','apartado')));

-- El historial es exclusivamente del admin: revela unidades vendidas y fechas.
create policy vsh_admin on public.vehicle_status_history for select to authenticated
  using (tenant_id = public.current_tenant_id());

-- El historial de slugs sí es público: el servidor lo necesita para resolver 301.
create policy slug_history_public on public.vehicle_slug_history for select to anon
  using (public.tenant_is_live(tenant_id));
create policy slug_history_admin on public.vehicle_slug_history for select to authenticated
  using (tenant_id = public.current_tenant_id());

-- ---- 11.5 Media -------------------------------------------------------
create policy media_admin on public.media for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy media_public on public.media for select to anon
  using (
    public.tenant_is_live(tenant_id)
    and deleted_at is null
    and exists (select 1 from public.vehicles v
                where v.id = vehicle_id and v.is_published
                  and v.status in ('disponible','apartado'))
  );

-- ---- 11.6 Contenido, servicios, ajustes -------------------------------
create policy content_admin on public.content_blocks for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy content_public on public.content_blocks for select to anon
  using (public.tenant_is_live(tenant_id) and is_visible);

create policy services_admin on public.services for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy services_public on public.services for select to anon
  using (public.tenant_is_live(tenant_id) and is_active
         and exists (select 1 from public.tenants t
                     where t.id = services.tenant_id and t.services_enabled));

create policy settings_admin on public.site_settings for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy settings_public on public.site_settings for select to anon
  using (public.tenant_is_live(tenant_id));

-- ---- 11.7 Leads y eventos --------------------------------------------
-- El admin ve y gestiona los suyos.
create policy leads_admin on public.leads for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy lead_notes_admin on public.lead_notes for all to authenticated
  using (tenant_id = public.current_tenant_id()) with check (tenant_id = public.current_tenant_id());
create policy lead_events_admin on public.lead_events for select to authenticated
  using (tenant_id = public.current_tenant_id());

-- El anónimo SOLO puede insertar, y con el estado forzado. NO tiene policy
-- de SELECT: no puede leer ni un lead propio (R4).
create policy leads_anon_insert on public.leads for insert to anon
  with check (public.tenant_is_live(tenant_id) and status = 'nuevo');

create policy lead_events_anon_insert on public.lead_events for insert to anon
  with check (public.tenant_is_live(tenant_id));

-- ---- 11.8 Créditos ----------------------------------------------------
-- El admin lee su consumo; solo el operador puede otorgar créditos.
create policy credits_read on public.ai_credit_usage for select to authenticated
  using (tenant_id = public.current_tenant_id() or public.is_platform_operator());
create policy credits_usage_insert on public.ai_credit_usage for insert to authenticated
  with check (
    tenant_id = public.current_tenant_id() and kind = 'usage'
    or public.is_platform_operator()
  );


-- =====================================================================
-- 12 · PERMISOS A NIVEL DE COLUMNA
-- Segunda línea de defensa del VIN (D16). Aunque una policy quedara mal
-- escrita, el rol anon no tiene permiso de leer estas columnas.
-- =====================================================================

revoke all on public.vehicles from anon;
grant select (
  id, tenant_id, brand_id, model_id, trim_name, year, color_exterior, color_interior,
  vehicle_type, mileage_km, transmission, fuel_type, engine, drivetrain,
  is_armored, armor_level_id, armorer_id, armor_origin, has_armor_certificate, armor_certifier,
  price, currency, price_on_request, status, is_featured,
  slug, description, highlights, video_url,
  flag_certified, flag_lien_free, flag_inspection,
  is_published, published_at, updated_at
) on public.vehicles to anon;
-- Excluidos a propósito: vin, is_consignment, whatsapp_override, reviewed_at,
-- reviewed_by, draft_started_at, sold_at, created_by, updated_by.

revoke all on public.leads from anon;
grant insert (tenant_id, vehicle_id, service_id, source, name, phone, email, message, extra) on public.leads to anon;

revoke all on public.lead_events from anon;
grant insert (tenant_id, vehicle_id, service_id, lead_id, event_type, session_id, referrer, path)
  on public.lead_events to anon;


-- =====================================================================
-- 13 · RPC PARA ESCRITURA ANÓNIMA
-- PostgREST devuelve la fila insertada, y sin policy de SELECT eso falla.
-- Estas funciones son la vía correcta desde el sitio público: validan,
-- deduplican y no devuelven datos.
-- =====================================================================

create or replace function public.track_event(
  p_tenant uuid, p_event text, p_vehicle uuid default null,
  p_service uuid default null, p_session text default null,
  p_referrer text default null, p_path text default null)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.tenant_is_live(p_tenant) then return; end if;
  if p_event not in ('page_view','whatsapp_click','phone_click') then
    raise exception 'Evento no permitido por esta vía';
  end if;

  -- Deduplicación de page_view por sesión, ventana de 30 minutos (R4 / EP4-01)
  if p_event = 'page_view' and p_session is not null and exists (
    select 1 from public.lead_events
     where tenant_id = p_tenant and session_id = p_session
       and vehicle_id is not distinct from p_vehicle
       and event_type = 'page_view'
       and created_at > now() - interval '30 minutes')
  then return; end if;

  insert into public.lead_events(tenant_id, vehicle_id, service_id, event_type, session_id, referrer, path)
  values (p_tenant, p_vehicle, p_service, p_event, p_session, left(p_referrer,500), left(p_path,300));
end $$;

create or replace function public.submit_lead(
  p_tenant uuid, p_source text, p_name text,
  p_phone text default null, p_email text default null, p_message text default null,
  p_vehicle uuid default null, p_service uuid default null,
  p_extra jsonb default '{}'::jsonb, p_consent boolean default false,
  p_session text default null, p_honeypot text default null)
returns void
language plpgsql security definer set search_path = public as $$
declare v_lead uuid;
begin
  if not public.tenant_is_live(p_tenant) then return; end if;
  if coalesce(p_honeypot,'') <> '' then return; end if;      -- bot: se descarta en silencio
  if not p_consent then raise exception 'Se requiere el consentimiento de privacidad'; end if;

  insert into public.leads(tenant_id, vehicle_id, service_id, source, name, phone, email, message, extra)
  values (p_tenant, p_vehicle, p_service, p_source, left(p_name,120),
          left(p_phone,20), left(p_email,160), left(p_message,2000), coalesce(p_extra,'{}'::jsonb))
  returning id into v_lead;

  insert into public.lead_events(tenant_id, vehicle_id, service_id, lead_id, event_type, session_id)
  values (p_tenant, p_vehicle, p_service, v_lead,
          case when p_source = 'servicio' then 'service_request' else 'form_submit' end, p_session);
end $$;

revoke all on function public.track_event  from public;
revoke all on function public.submit_lead  from public;
grant execute on function public.track_event to anon, authenticated;
grant execute on function public.submit_lead to anon, authenticated;


-- =====================================================================
-- 14 · VISTAS DE APOYO AL DASHBOARD (§9, C3/S8)
-- Las tres métricas viven separadas por diseño.
-- =====================================================================

create or replace view public.v_vehicle_metrics
with (security_invoker = true) as
select
  v.id as vehicle_id, v.tenant_id,
  count(*) filter (where e.event_type = 'page_view')                                as views,
  count(*) filter (where e.event_type in ('whatsapp_click','phone_click'))          as contact_intents,
  count(*) filter (where e.event_type in ('form_submit','service_request'))         as leads,
  max(e.created_at)                                                                  as last_event_at
from public.vehicles v
left join public.lead_events e on e.vehicle_id = v.id
group by v.id, v.tenant_id;

-- KPI 2: frescura del inventario publicado (C2 / EP2-12)
create or replace view public.v_inventory_freshness
with (security_invoker = true) as
select
  tenant_id,
  count(*)                                                                     as published,
  count(*) filter (where reviewed_at > now() - interval '7 days')               as reviewed_7d,
  round(100.0 * count(*) filter (where reviewed_at > now() - interval '7 days')
        / nullif(count(*),0), 1)                                                as freshness_pct
from public.vehicles
where is_published and status in ('disponible','apartado')
group by tenant_id;

-- KPI 1: tiempo de captura hasta publicar
create or replace view public.v_publish_time
with (security_invoker = true) as
select tenant_id,
       avg(published_at - draft_started_at) as avg_time_to_publish,
       count(*)                             as sample
from public.vehicles
where published_at is not null
group by tenant_id;


-- =====================================================================
-- 15 · SEMILLA MÍNIMA PARA AFYSA (ajustar el uuid al tenant real)
-- =====================================================================
-- insert into public.tenants (slug, name, primary_domain, status, services_enabled)
-- values ('afysa','AFYSA','afysa.com','borrador', true);
--
-- Categorías (§5): Autos Blindados · Camionetas Blindadas · Pick Up's Blindadas
--                  Autos Clásicos · Vehículos sin Blindaje · Lanchas y Motos
-- Niveles: III · IIIA · IV · V · VR4 · VR6 · VR7 · VR9  [confirmar con AFYSA]
-- =====================================================================
