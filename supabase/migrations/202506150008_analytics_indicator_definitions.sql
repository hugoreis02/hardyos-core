-- HardyOS — Dynamic Indicator Definitions (Fase 7.3)

create table if not exists public.analytics_indicator_definitions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  description text not null default '',
  source_type text not null default 'analytics_events',
  metric_type text not null default 'count',
  group_by text,
  filters jsonb not null default '{}'::jsonb,
  visualization_type text not null default 'number',
  created_by uuid not null references public.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_analytics_indicator_defs_org
  on public.analytics_indicator_definitions(organization_id);

create index if not exists idx_analytics_indicator_defs_org_created
  on public.analytics_indicator_definitions(organization_id, created_at desc);

-- RLS
alter table public.analytics_indicator_definitions enable row level security;
alter table public.analytics_indicator_definitions force row level security;

revoke all on public.analytics_indicator_definitions from anon, authenticated;
grant select, insert, update, delete on public.analytics_indicator_definitions to authenticated;

drop policy if exists analytics_indicator_defs_select on public.analytics_indicator_definitions;
create policy analytics_indicator_defs_select on public.analytics_indicator_definitions
  for select to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicator_defs_insert on public.analytics_indicator_definitions;
create policy analytics_indicator_defs_insert on public.analytics_indicator_definitions
  for insert to authenticated
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicator_defs_update on public.analytics_indicator_definitions;
create policy analytics_indicator_defs_update on public.analytics_indicator_definitions
  for update to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()))
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists analytics_indicator_defs_delete on public.analytics_indicator_definitions;
create policy analytics_indicator_defs_delete on public.analytics_indicator_definitions
  for delete to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));
