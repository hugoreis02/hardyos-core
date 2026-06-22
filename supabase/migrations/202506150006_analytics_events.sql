-- HardyOS — Hard Analytics persistence (Fase 7.1)
-- Tabela principal de eventos + persistência de indicadores/lançamentos (UI existente).

-- ── 1. ANALYTICS_EVENTS ──────────────────────────────────────────────────────

create table if not exists public.analytics_events (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references public.users(id) on delete cascade,
  event_type text not null,
  title text,
  description text,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_analytics_events_org_created
  on public.analytics_events(organization_id, created_at desc);

create index if not exists idx_analytics_events_type
  on public.analytics_events(organization_id, event_type);

-- ── 2. ANALYTICS_INDICATORS (domínio existente — UI) ─────────────────────────

create table if not exists public.analytics_indicators (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  sector_id uuid not null references public.corporate_sectors(id) on delete restrict,
  name text not null,
  description text not null default '',
  unit text not null default 'number',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_analytics_indicators_org
  on public.analytics_indicators(organization_id);

create index if not exists idx_analytics_indicators_sector
  on public.analytics_indicators(organization_id, sector_id);

-- ── 3. ANALYTICS_INDICATOR_ENTRIES (domínio existente — UI) ────────────────

create table if not exists public.analytics_indicator_entries (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  indicator_id uuid not null references public.analytics_indicators(id) on delete cascade,
  period text not null,
  actual_value double precision not null,
  target_value double precision,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_analytics_entries_org
  on public.analytics_indicator_entries(organization_id);

create index if not exists idx_analytics_entries_indicator
  on public.analytics_indicator_entries(organization_id, indicator_id);

-- ── 4. RLS ───────────────────────────────────────────────────────────────────

alter table public.analytics_events enable row level security;
alter table public.analytics_indicators enable row level security;
alter table public.analytics_indicator_entries enable row level security;

alter table public.analytics_events force row level security;
alter table public.analytics_indicators force row level security;
alter table public.analytics_indicator_entries force row level security;

revoke all on public.analytics_events from anon, authenticated;
revoke all on public.analytics_indicators from anon, authenticated;
revoke all on public.analytics_indicator_entries from anon, authenticated;

grant select, insert, update on public.analytics_events to authenticated;
grant select, insert, update, delete on public.analytics_indicators to authenticated;
grant select, insert, update, delete on public.analytics_indicator_entries to authenticated;

-- analytics_events
drop policy if exists analytics_events_select on public.analytics_events;
create policy analytics_events_select on public.analytics_events
  for select to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_events_insert on public.analytics_events;
create policy analytics_events_insert on public.analytics_events
  for insert to authenticated
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_events_update on public.analytics_events;
create policy analytics_events_update on public.analytics_events
  for update to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()))
  with check (organization_id in (select public.hardyos_user_organization_ids()));

-- analytics_indicators
drop policy if exists analytics_indicators_select on public.analytics_indicators;
create policy analytics_indicators_select on public.analytics_indicators
  for select to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicators_insert on public.analytics_indicators;
create policy analytics_indicators_insert on public.analytics_indicators
  for insert to authenticated
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicators_update on public.analytics_indicators;
create policy analytics_indicators_update on public.analytics_indicators
  for update to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()))
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicators_delete on public.analytics_indicators;
create policy analytics_indicators_delete on public.analytics_indicators
  for delete to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

-- analytics_indicator_entries
drop policy if exists analytics_entries_select on public.analytics_indicator_entries;
create policy analytics_entries_select on public.analytics_indicator_entries
  for select to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_entries_insert on public.analytics_indicator_entries;
create policy analytics_entries_insert on public.analytics_indicator_entries
  for insert to authenticated
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_entries_update on public.analytics_indicator_entries;
create policy analytics_entries_update on public.analytics_indicator_entries
  for update to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()))
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_entries_delete on public.analytics_indicator_entries;
create policy analytics_entries_delete on public.analytics_indicator_entries
  for delete to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));
