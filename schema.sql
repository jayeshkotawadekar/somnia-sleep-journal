-- SOMNIA production schema foundation (apply only after reviewing project settings)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null check (plan in ('lifetime','premium','none')),
  status text not null default 'active' check (status in ('active','grace','expired','revoked')),
  valid_until timestamptz,
  source text not null default 'gumroad',
  updated_at timestamptz not null default now()
);

create table if not exists public.sleep_entries (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  start_at timestamptz not null,
  end_at timestamptz not null,
  timezone text not null,
  quality text,
  note text,
  version bigint not null default 1,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (end_at > start_at)
);

create table if not exists public.nap_entries (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  start_at timestamptz not null,
  end_at timestamptz not null,
  timezone text not null,
  quality text,
  note text,
  version bigint not null default 1,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  check (end_at > start_at)
);

create table if not exists public.diary_entries (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  entry_date date not null,
  mood text,
  note text not null,
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);

create table if not exists public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  sleep_goal_minutes integer not null default 480 check (sleep_goal_minutes between 60 and 960),
  theme text not null default 'dark' check (theme in ('dark','light','system')),
  time_format text not null default '24h' check (time_format in ('12h','24h')),
  week_starts_on smallint not null default 1 check (week_starts_on in (0,1)),
  timezone text not null default 'UTC',
  updated_at timestamptz not null default now()
);

create table if not exists public.license_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  gumroad_product_id text not null,
  license_key_hash text not null,
  plan text not null check (plan in ('lifetime','premium')),
  status text not null check (status in ('active','cancelled','expired','refunded','disputed','revoked')),
  valid_until timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (gumroad_product_id, license_key_hash)
);

create table if not exists public.sync_devices (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  device_label text,
  last_sync_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists sleep_entries_user_start_idx on public.sleep_entries(user_id,start_at);
create index if not exists nap_entries_user_start_idx on public.nap_entries(user_id,start_at);
create index if not exists diary_entries_user_date_idx on public.diary_entries(user_id,entry_date);

alter table public.profiles enable row level security;
alter table public.entitlements enable row level security;
alter table public.sleep_entries enable row level security;
alter table public.nap_entries enable row level security;
alter table public.diary_entries enable row level security;
alter table public.user_settings enable row level security;
alter table public.license_records enable row level security;
alter table public.sync_devices enable row level security;

create policy "profiles own read" on public.profiles for select using (auth.uid()=id);
create policy "profiles own update" on public.profiles for update using (auth.uid()=id) with check (auth.uid()=id);
create policy "entitlements own read" on public.entitlements for select using (auth.uid()=user_id);
create policy "sleep own access" on public.sleep_entries for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "naps own access" on public.nap_entries for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "diary own access" on public.diary_entries for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "settings own access" on public.user_settings for all using (auth.uid()=user_id) with check (auth.uid()=user_id);
create policy "licenses own read" on public.license_records for select using (auth.uid()=user_id);
create policy "devices own access" on public.sync_devices for all using (auth.uid()=user_id) with check (auth.uid()=user_id);

-- IMPORTANT:
-- Never expose Gumroad secrets or service-role credentials in browser code.
-- Add owner-only admin policies/functions separately after defining the owner's auth UUID.
-- Resolve sync conflicts in a trusted server function using version checks.
