-- Delivery settings and orders storage
-- NOTE: Review RLS policies for your security model before running in production.

create extension if not exists "pgcrypto";

create sequence if not exists delivery_order_number;

create table if not exists public.delivery_settings (
  user_id uuid primary key,
  settings jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.delivery_orders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  numero bigint not null default nextval('delivery_order_number'),
  public_id text generated always as ('DLV-' || numero::text) stored,
  origem text,
  status text,
  total numeric,
  payload jsonb not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists delivery_orders_user_id_idx on public.delivery_orders(user_id);
create index if not exists delivery_orders_user_id_created_at_idx on public.delivery_orders(user_id, created_at desc);
create index if not exists delivery_orders_user_id_status_idx on public.delivery_orders(user_id, status);

alter table public.delivery_settings enable row level security;
alter table public.delivery_orders enable row level security;

-- Settings policies
create policy if not exists "delivery_settings_select_public"
  on public.delivery_settings
  for select
  using (true);

create policy if not exists "delivery_settings_insert_authenticated"
  on public.delivery_settings
  for insert
  with check (auth.role() = 'authenticated');

create policy if not exists "delivery_settings_update_authenticated"
  on public.delivery_settings
  for update
  using (auth.role() = 'authenticated');

-- Orders policies
create policy if not exists "delivery_orders_select_public"
  on public.delivery_orders
  for select
  using (true);

create policy if not exists "delivery_orders_insert_public"
  on public.delivery_orders
  for insert
  with check (true);

create policy if not exists "delivery_orders_update_authenticated"
  on public.delivery_orders
  for update
  using (auth.role() = 'authenticated');
