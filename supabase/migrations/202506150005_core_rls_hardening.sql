-- HardyOS Core — RLS Hardening (Fase 6.8)
-- Complementa 202506150002_core_rls.sql sem alterar policies existentes de isolamento.
--
-- Objetivos:
-- - Policies de INSERT/UPDATE ausentes em organizations
-- - SELECT/INSERT/UPDATE em organization_memberships compatível com listagem de membros
-- - Visibilidade de colegas via função SECURITY DEFINER (não depende de RLS aninhado)

-- ── 1. Função auxiliar: usuários das mesmas organizações ─────────────────────

create or replace function public.hardyos_colleague_user_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select distinct om.user_id
  from public.organization_memberships om
  where om.organization_id in (select public.hardyos_user_organization_ids());
$$;

comment on function public.hardyos_colleague_user_ids() is
  'Usuários Core visíveis via memberships compartilhadas (SECURITY DEFINER).';

-- ── 2. ORGANIZATIONS — INSERT / UPDATE ───────────────────────────────────────

drop policy if exists org_insert on public.organizations;
create policy org_insert on public.organizations
  for insert
  to authenticated
  with check (true);

drop policy if exists org_update on public.organizations;
create policy org_update on public.organizations
  for update
  to authenticated
  using (
    id in (select public.hardyos_user_organization_ids())
  )
  with check (
    id in (select public.hardyos_user_organization_ids())
  );

-- ── 3. USERS — SELECT colegas (substitui subquery sujeita a RLS aninhado) ───

drop policy if exists user_select_isolation on public.users;
create policy user_select_isolation on public.users
  for select
  to authenticated
  using (
    id = public.hardyos_core_user_id()
    or id in (select public.hardyos_colleague_user_ids())
  );

-- ── 4. ORGANIZATION_MEMBERSHIPS — SELECT / INSERT / UPDATE ───────────────────

grant select, insert, update on public.organization_memberships to authenticated;

drop policy if exists membership_isolation on public.organization_memberships;

drop policy if exists membership_select on public.organization_memberships;
create policy membership_select on public.organization_memberships
  for select
  to authenticated
  using (
    organization_id in (select public.hardyos_user_organization_ids())
  );

drop policy if exists membership_insert on public.organization_memberships;
create policy membership_insert on public.organization_memberships
  for insert
  to authenticated
  with check (
    user_id = public.hardyos_core_user_id()
    and organization_id is not null
  );

drop policy if exists membership_update on public.organization_memberships;
create policy membership_update on public.organization_memberships
  for update
  to authenticated
  using (
    organization_id in (select public.hardyos_user_organization_ids())
  )
  with check (
    organization_id in (select public.hardyos_user_organization_ids())
  );

-- ── 5. Verificação pós-deploy ────────────────────────────────────────────────
--
-- SELECT tablename, policyname, cmd
-- FROM pg_policies
-- WHERE schemaname = 'public'
--   AND tablename IN (
--     'organizations', 'organization_units', 'users',
--     'corporate_sectors', 'organization_memberships', 'core_audit_logs'
--   )
-- ORDER BY tablename, cmd, policyname;
