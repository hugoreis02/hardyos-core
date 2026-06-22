-- HardyOS Core — Row Level Security (Fase 6.5)
-- Última linha de defesa multi-tenant: isolamento por organization_id via memberships.
--
-- PRÉ-REQUISITO: Core User vinculado ao Supabase Auth via users.auth_user_id = auth.uid()
-- O app sincroniza auth_user_id no login (AuthService).

-- ── 1. Vínculo Supabase Auth → Core User ─────────────────────────────────────

alter table public.users
  add column if not exists auth_user_id uuid unique references auth.users(id) on delete set null;

create index if not exists idx_users_auth_user_id
  on public.users(auth_user_id);

-- ── 2. Funções auxiliares (SECURITY DEFINER, search_path fixo) ───────────────

create or replace function public.hardyos_core_user_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
  select id
  from public.users
  where auth_user_id = auth.uid()
  limit 1;
$$;

comment on function public.hardyos_core_user_id() is
  'Resolve o Core User (users.id) a partir do JWT auth.uid().';

create or replace function public.hardyos_user_organization_ids()
returns setof uuid
language sql
stable
security definer
set search_path = public
as $$
  select organization_id
  from public.organization_memberships
  where user_id = public.hardyos_core_user_id();
$$;

comment on function public.hardyos_user_organization_ids() is
  'Organizações às quais o usuário autenticado pertence.';

-- ── 3. Habilitar RLS em TODAS as tabelas do Core ─────────────────────────────

alter table public.organizations enable row level security;
alter table public.organization_units enable row level security;
alter table public.users enable row level security;
alter table public.corporate_sectors enable row level security;
alter table public.organization_memberships enable row level security;

-- Força RLS inclusive para o owner (defesa em profundidade)
alter table public.organizations force row level security;
alter table public.organization_units force row level security;
alter table public.users force row level security;
alter table public.corporate_sectors force row level security;
alter table public.organization_memberships force row level security;

-- ── 4. Revogar acesso implícito e exigir policies ───────────────────────────

revoke all on public.organizations from anon, authenticated;
revoke all on public.organization_units from anon, authenticated;
revoke all on public.users from anon, authenticated;
revoke all on public.corporate_sectors from anon, authenticated;
revoke all on public.organization_memberships from anon, authenticated;

grant select, insert, update on public.organizations to authenticated;
grant select, insert, update on public.organization_units to authenticated;
grant select, insert, update on public.users to authenticated;
grant select, insert, update, delete on public.corporate_sectors to authenticated;
grant select on public.organization_memberships to authenticated;

-- ── 5. ORGANIZATIONS ─────────────────────────────────────────────────────────

drop policy if exists org_select on public.organizations;
create policy org_select on public.organizations
  for select
  to authenticated
  using (
    id in (select public.hardyos_user_organization_ids())
  );

-- ── 6. ORGANIZATION_UNITS ────────────────────────────────────────────────────

drop policy if exists org_unit_isolation on public.organization_units;
create policy org_unit_isolation on public.organization_units
  for all
  to authenticated
  using (
    organization_id in (select public.hardyos_user_organization_ids())
  )
  with check (
    organization_id in (select public.hardyos_user_organization_ids())
  );

-- ── 7. CORPORATE_SECTORS ─────────────────────────────────────────────────────

drop policy if exists sector_isolation on public.corporate_sectors;
create policy sector_isolation on public.corporate_sectors
  for all
  to authenticated
  using (
    organization_id in (select public.hardyos_user_organization_ids())
  )
  with check (
    organization_id in (select public.hardyos_user_organization_ids())
  );

-- ── 8. USERS ─────────────────────────────────────────────────────────────────

drop policy if exists user_select_isolation on public.users;
create policy user_select_isolation on public.users
  for select
  to authenticated
  using (
    id = public.hardyos_core_user_id()
    or id in (
      select om.user_id
      from public.organization_memberships om
      where om.organization_id in (select public.hardyos_user_organization_ids())
    )
  );

drop policy if exists user_insert_self on public.users;
create policy user_insert_self on public.users
  for insert
  to authenticated
  with check (
    auth_user_id = auth.uid()
  );

drop policy if exists user_update_self on public.users;
create policy user_update_self on public.users
  for update
  to authenticated
  using (
    auth_user_id = auth.uid()
    or (
      auth_user_id is null
      and lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
    )
  )
  with check (
    auth_user_id = auth.uid()
  );

-- ── 9. ORGANIZATION_MEMBERSHIPS ──────────────────────────────────────────────

drop policy if exists membership_isolation on public.organization_memberships;
create policy membership_isolation on public.organization_memberships
  for select
  to authenticated
  using (
    user_id = public.hardyos_core_user_id()
  );

-- ── 10. Verificação de conformidade (executar manualmente pós-deploy) ────────
--
-- SELECT tablename, rowsecurity
-- FROM pg_tables
-- WHERE schemaname = 'public'
--   AND tablename IN (
--     'organizations', 'organization_units', 'users',
--     'corporate_sectors', 'organization_memberships'
--   );
-- → rowsecurity deve ser true em todas.
--
-- SELECT schemaname, tablename, policyname, cmd
-- FROM pg_policies
-- WHERE schemaname = 'public'
-- ORDER BY tablename, policyname;
