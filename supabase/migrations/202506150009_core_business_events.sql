-- HardyOS — Core Business Event Input Layer (Fase 7.3.1)

create table if not exists public.core_business_events (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references public.users(id) on delete cascade,
  module_source text not null default 'analytics',
  event_type text not null,
  event_category text not null,
  title text,
  description text,
  value double precision,
  currency text,
  related_entity_type text,
  related_entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_core_business_events_org_created
  on public.core_business_events(organization_id, created_at desc);

create index if not exists idx_core_business_events_org_type
  on public.core_business_events(organization_id, event_type);

create index if not exists idx_core_business_events_org_entity
  on public.core_business_events(organization_id, related_entity_type, related_entity_id);

-- RLS
alter table public.core_business_events enable row level security;
alter table public.core_business_events force row level security;

revoke all on public.core_business_events from anon, authenticated;
grant select, insert, update, delete on public.core_business_events to authenticated;

drop policy if exists core_business_events_select on public.core_business_events;
create policy core_business_events_select on public.core_business_events
  for select to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists core_business_events_insert on public.core_business_events;
create policy core_business_events_insert on public.core_business_events
  for insert to authenticated
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists core_business_events_update on public.core_business_events;
create policy core_business_events_update on public.core_business_events
  for update to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()))
  with check (organization_id in (select public.hardyos_user_organization_ids()));

drop policy if exists core_business_events_delete on public.core_business_events;
create policy core_business_events_delete on public.core_business_events
  for delete to authenticated
  using (organization_id in (select public.hardyos_user_organization_ids()));
