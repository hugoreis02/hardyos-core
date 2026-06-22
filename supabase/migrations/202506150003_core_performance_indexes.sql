-- HardyOS Core — Performance indexes (Fase 6.6)
-- Índices compostos alinhados a filtros RLS e queries multi-tenant.

-- organization_memberships: lookups por usuário e por organização
create index if not exists idx_memberships_user_org
  on public.organization_memberships(user_id, organization_id);

create index if not exists idx_memberships_org_user
  on public.organization_memberships(organization_id, user_id);

create index if not exists idx_memberships_org_sector
  on public.organization_memberships(organization_id, corporate_sector_id);

-- corporate_sectors: filtros por organização + id
create index if not exists idx_sectors_org_id
  on public.corporate_sectors(organization_id, id);

create index if not exists idx_sectors_org_status
  on public.corporate_sectors(organization_id, status);

-- organization_units
create index if not exists idx_units_org_id
  on public.organization_units(organization_id, id);

-- users: email (unique) + auth link
create index if not exists idx_users_email_lower
  on public.users(lower(email));

-- organizations: status para listagens futuras
create index if not exists idx_organizations_status
  on public.organizations(status);

-- Otimização de plano: memberships filtradas por user_id (RLS helper)
create index if not exists idx_memberships_user_only
  on public.organization_memberships(user_id)
  where user_id is not null;

analyze public.organizations;
analyze public.organization_memberships;
analyze public.corporate_sectors;
analyze public.users;
analyze public.organization_units;
