-- HardyOS Core schema — Fase 6.2
-- RLS será aplicado na Fase 6.5

create extension if not exists "pgcrypto";

create table if not exists organizations (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('pf', 'pj')),
  document text not null,
  name text not null,
  trade_name text,
  status text not null default 'active' check (status in ('active', 'inactive')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists organization_units (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  type text not null default 'matriz',
  created_at timestamptz not null default now()
);

create index if not exists idx_organization_units_org
  on organization_units(organization_id);

create table if not exists corporate_sectors (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references organizations(id) on delete cascade,
  name text not null,
  status text not null default 'active' check (status in ('active', 'inactive')),
  created_at timestamptz not null default now()
);

create index if not exists idx_corporate_sectors_org
  on corporate_sectors(organization_id);

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists organization_memberships (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references users(id) on delete cascade,
  organization_id uuid not null references organizations(id) on delete cascade,
  corporate_sector_id uuid not null references corporate_sectors(id),
  role text not null default 'user' check (role in ('master', 'admin', 'user')),
  status text not null default 'active' check (status in ('active', 'inactive')),
  created_at timestamptz not null default now(),
  unique (user_id, organization_id)
);

create index if not exists idx_organization_memberships_org
  on organization_memberships(organization_id);

create index if not exists idx_organization_memberships_user
  on organization_memberships(user_id);
