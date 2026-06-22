-- HardyOS Core — Audit logs (Fase 6.6)
-- Camada de auditoria infra-only (não altera domínio).

create table if not exists public.core_audit_logs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid references public.organizations(id) on delete set null,
  actor_user_id uuid references public.users(id) on delete set null,
  action_type text not null,
  entity_type text not null,
  entity_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_audit_logs_org_created
  on public.core_audit_logs(organization_id, created_at desc);

create index if not exists idx_audit_logs_actor_created
  on public.core_audit_logs(actor_user_id, created_at desc);

create index if not exists idx_audit_logs_action
  on public.core_audit_logs(action_type, created_at desc);

alter table public.core_audit_logs enable row level security;
alter table public.core_audit_logs force row level security;

revoke all on public.core_audit_logs from anon;
grant select, insert on public.core_audit_logs to authenticated;

drop policy if exists audit_logs_select on public.core_audit_logs;
create policy audit_logs_select on public.core_audit_logs
  for select
  to authenticated
  using (
    organization_id is null
    or organization_id in (select public.hardyos_user_organization_ids())
  );

drop policy if exists audit_logs_insert on public.core_audit_logs;
create policy audit_logs_insert on public.core_audit_logs
  for insert
  to authenticated
  with check (
    organization_id is null
    or organization_id in (select public.hardyos_user_organization_ids())
  );

comment on table public.core_audit_logs is
  'Auditoria operacional do Core HardyOS (Fase 6.6).';
