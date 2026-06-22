# HARDYOS ARCHITECTURE CHARTER

**Versão:** 1.2 — Revisão D  
**Status:** Oficial  
**Escopo:** HardyOS Core (Flutter)

---

## 1. Visão Geral

O HardyOS é um ecossistema SaaS modular composto por três camadas oficiais:

```
HardyOS
├── Central Operacional (Home)
├── Core
│   ├── Organizações
│   ├── Usuários Organizacionais
│   └── Setores Corporativos
├── Aplicativos (Apps instalados)
│   └── Hardy Analytics (e futuros apps)
└── Marketplace
```

O produto opera em memória nesta fase de evolução. Persistência, APIs e autenticação real são escopo de fases posteriores.

---

## 2. Hierarquia de Scopes

A navegação e o contexto operacional seguem hierarquia obrigatória:

```
AuthScope
    ↓
CompanyScope          → Organizações e seleção ativa
    ↓
OrganizationScope   → Setores Corporativos e Usuários
    ↓
ModuleScope           → Módulo / aplicativo ativo
    ↓
Apps e páginas
```

### Regras

- `CompanyScope` gerencia organizações (PF/PJ) e a organização selecionada.
- `OrganizationScope` é a fonte oficial de Setores Corporativos e Usuários Organizacionais.
- `ModuleScope` controla o módulo ativo via `ModuleRegistry`.
- Apps consomem dados organizacionais do Core; não duplicam entidades de setor.

---

## 3. Module Registry

O `ModuleRegistry` é a **única fonte de verdade** de módulos do ecossistema.

### Categorias (`ModuleCategory`)

| Categoria | Descrição |
|-----------|-----------|
| `core` | Módulos nativos da plataforma |
| `apps` | Aplicativos instaláveis do ecossistema |
| `marketplace` | Contratação e gestão de aplicativos |

### Status (`ModuleStatus`)

| Status | Significado |
|--------|-------------|
| `active` | Funcional e utilizável |
| `development` | Parcialmente implementado |
| `disabled` | Oculto do ecossistema visível |

### Getters derivados

| Getter | Uso |
|--------|-----|
| `coreModules` | Módulos Core (exceto Central Operacional) |
| `installedApps` | Aplicativos instalados (categoria APPS) |
| `dropdownModules` | Central + Apps + Marketplace |
| `ecosystemMonitoredModules` | Mesmo conjunto monitorado pelo Hardy |

---

## 4. Navegação

### Sidebar

Exibe a estrutura completa do ecossistema:

- Central Operacional
- Módulos Core (Organizações, Usuários, Setores Corporativos)
- Aplicativos instalados
- Marketplace

Sem indicadores de status na sidebar (apenas ícone e nome).

### Dropdown superior

Representa **aplicativos instalados + Central + Marketplace**.

Não inclui módulos internos do Core.

Status exibido apenas por bolinha colorida (sem texto).

### Central Operacional

A seção "Módulos do Ecossistema" exibe **somente aplicativos instalados** (`installedApps`).

Core, Central e Marketplace não aparecem como cards de aplicativo.

---

## 5. Core Organizacional

### Hierarquia de dados

```
Organização (PF/PJ)
    ↓
Setor Corporativo
    ↓
Usuário Organizacional
```

### Entidades

**Organization**
- `id`, `type` (PF/PJ), `document`, `name`, `tradeName`, `status`, `units`

**CorporateSector**
- `id`, `organizationId`, `name`, `status`, `createdAt`

**OrganizationUser**
- `id`, `organizationId`, `corporateSectorId`, `name`, `email`, `role`, `status`, `createdAt`
- Roles informativas: `master`, `admin`, `user` (sem autorização nesta fase)

### Fonte de dados

`OrganizationScope` / `OrganizationContext` é a fonte oficial em memória.

---

## 6. Hardy Analytics (App)

### Regra arquitetural

```
Core
└── CorporateSector

Hard Analytics
├── Indicator   (sectorId → CorporateSector.id)
└── Entry
```

- Analytics **não possui** CRUD próprio de setores.
- Setores vêm de `OrganizationScope.corporateSectors`.
- Indicadores referenciam `CorporateSector.id` via campo `sectorId`.
- Banner organizacional obrigatório no layout do app.
- Troca de organização atualiza setores, indicadores e lançamentos automaticamente.

---

## 7. Separação de Camadas

### Direção permitida

```
modules → core
modules → shared
shared → core
core → (sem dependência de modules)
```

### Proibido

- `core` importar páginas de `modules` (dívida conhecida — roteamento via `ModulePageRegistry`)
- Duplicar entidades organizacionais dentro de Apps
- Catálogos paralelos de módulos fora do `ModuleRegistry`

---

## 8. Componentes Globais

Componentes utilizados em múltiplos módulos devem residir em:

- `lib/core/organization/widgets/` — contexto organizacional
- `lib/shared/` — layout e widgets transversais

Não devem ficar dentro de módulos específicos (ex.: `modules/companies/widgets/`).

---

## 9. Terminologia Oficial

| Conceito | Termo UI | Termo técnico legado |
|----------|----------|----------------------|
| Organização | Organizações | `empresas`, `Company` (aliases em depreciação) |
| Setor | Setores Corporativos | — |
| Usuário | Usuários Organizacionais | — |
| App | Aplicativos | `ModuleCategory.apps` |

---

## 10. Camada de Infraestrutura (Supabase)

A partir da Fase 6, a persistência externa é acessada exclusivamente via:

```
lib/infrastructure/supabase/
├── supabase.dart                  → export barrel
├── supabase_config.dart           → variáveis de ambiente
├── supabase_exception.dart        → erros controlados
└── hardyos_supabase_client.dart   → singleton oficial
```

### Regras

- **Única porta de entrada:** `HardyOsSupabaseClient.instance`
- **Proibido:** importar `supabase_flutter` ou SDK Supabase em Core, Apps ou Analytics
- **Variáveis:** `SUPABASE_URL` e `SUPABASE_ANON_KEY` via `--dart-define`
- **Singleton:** uma inicialização por processo

### Preparado para Fase 6.2+

- Auth (`auth`)
- Database / PostgREST (`from`)
- Storage (`storage`)
- RLS no backend PostgreSQL

---

## 11. Restrições por Fase

### Fases 1–5 (concluídas)

- Dados em memória via Contexts e mocks
- Sem persistência externa

### Fase 6.1 (infraestrutura)

- Client Supabase centralizado
- Sem repositories, migrations ou regras de domínio na infra

### Fase 6.2 (persistência Core)

- Camadas `core/domain`, `core/application`, `core/infrastructure`
- Repositories: `OrganizationRepository`, `CorporateSectorRepository`, `UserRepository`
- `OrganizationActiveContext` para organização ativa da sessão
- Isolamento multi-tenant via `organization_id` em todas as queries
- Schema SQL em `supabase/migrations/` (RLS na Fase 6.5)
- Fallback mock automático quando Supabase não está configurado

### Fase 6.3 (autenticação Core)

- `AuthService` em `core/application/auth/`
- `AuthSessionContext` — sessão global (Core User + memberships + org ativa)
- Supabase Auth → sync automático → Core User
- Resolução multi-organização pós-login
- Logout limpa sessão e `OrganizationActiveContext`

### Fase 6.5 (RLS — produção multi-tenant)

- RLS ativo e forçado em todas as tabelas Core
- Policies baseadas em `auth.uid()` → `users.auth_user_id` → `organization_memberships`
- Funções auxiliares: `hardyos_core_user_id()`, `hardyos_user_organization_ids()`
- Migration: `supabase/migrations/202506150002_core_rls.sql`
- Banco como última linha de defesa — app reforça, RLS garante

### Fase 6.6 (production hardening — Charter v1.3)

- Índices compostos multi-tenant (`202506150003_core_performance_indexes.sql`)
- `TenantQueryGuard` + `MultiTenantIntegrity` — validação infra-only
- `CoreAuditService` + tabela `core_audit_logs`
- `HardyOsLogger` — logging estruturado (infra-only)
- Seeds isolados: `supabase/seeds/{production,development,demo}.sql`
- Repositories instrumentados (guard + audit + log) sem alterar domínio

### Passkeys Web (módulo opcional — Charter v1.3)

- Localização: `lib/features/auth/passkeys_web/`
- **Fora do Core** — não importar no bootstrap global (`main.dart`)
- `PasskeysAuthAdapter` + `NoPasskeysAuthAdapter` (fallback)
- Feature flag: `HARDYOS_PASSKEYS_ENABLED` (default: false)
- Supabase Auth permanece autenticação oficial

### Fase 6.7 (observabilidade operacional — Charter v1.3)

- `health/` — framework de health checks (AUTH, Supabase, Core, multi-tenant, auditoria)
- `EcosystemHealthService` + `EcosystemHealthSnapshot`
- `ObservabilityEvent` + `ObservabilityTimeline` (500 eventos em memória)
- `ErrorRegistry` — agregação de erros não fatais
- `EcosystemMetrics` + `EcosystemDiagnosticService`
- `EcosystemObservabilityBootstrap` — wiring infra-only, sem UI
- Preparação para futura Central de Operações HardyOS

### Fase 6.8 (production readiness gate — Charter v1.3)

- Migration `202506150005_core_rls_hardening.sql` — policies INSERT/UPDATE + memberships
- `MembershipIntegrity` — validação centralizada de memberships
- `ContextSynchronizationGuard` — verificações defensivas sessão/contextos
- Unificação seleção de org via `AuthSessionContext.selectOrganization`
- Preservação de org ativa em refresh Auth (`preserveActiveOrganizationId`)
- `SessionOrganizationRegistry` fail-closed
- `ObservabilityHooks` — integração ErrorRegistry/Timeline

### Fase 7.1 (Hard Analytics — persistência Supabase)

- Migration `202506150006_analytics_events.sql` + tabelas indicadores/lançamentos
- RLS multi-tenant via `hardyos_user_organization_ids()`
- `AnalyticsSupabaseDatasource` — sem mock/global memory
- `AnalyticsService` — injeta `OrganizationActiveContext` + `AuthSessionContext`
- `createEvent()` com tenant enforcement (WRITE)
- UI existente preservada — controllers via service

### Fase 7.2 (Hard Analytics — intelligence layer)

- Migration `202506150007_analytics_query_functions.sql` — agregações SQL
- `AnalyticsQueryService` — leitura exclusiva (métricas, agregações, timeline)
- `AnalyticsMetrics` — DTO de overview (`totalEvents`, `eventsByType`, etc.)
- Separação WRITE (`AnalyticsService`) / READ (`AnalyticsQueryService`)
- Dashboard overview expandido com inteligência operacional (eventos reais)

### Fase 7.3 (Hard Analytics — dynamic indicator builder)

- Migration `202506150008_analytics_indicator_definitions.sql` + RLS
- `AnalyticsIndicatorDefinition` — indicadores configuráveis por organização
- `AnalyticsIndicatorRepository` + `AnalyticsIndicatorService` — CRUD multi-tenant
- `AnalyticsQueryService.executeIndicator()` — execução via Query Layer
- `AnalyticsIndicatorExecutor` — agregações count/sum/avg/rate
- UI: Construtor de Indicadores + Dashboard Dinâmico

### Fase 7.3.1 (Core Business Event Input Layer)

- Migration `202506150009_core_business_events.sql` + RLS
- `CoreBusinessEvent` — fonte primária de fatos de negócio
- `CoreBusinessEventService` + `CoreBusinessEventRepository`
- Pipeline: `core_business_events` → `analytics_events` (compat 7.1) → Query Layer
- `BusinessEventType` padronizado — substitui `_recordMutationEvent` direto
- Fail-safe: logging analítico não bloqueia mutações da UI

---

## 12. Critérios de Conformidade

Um módulo ou feature é conforme quando:

1. Está registrado no `ModuleRegistry` com categoria e status corretos.
2. Setores e usuários vêm do `OrganizationScope`.
3. Apps não duplicam dados organizacionais.
4. Navegação deriva do Registry (sidebar, dropdown, Central).
5. Componentes globais residem em `core` ou `shared`.

---

## Histórico de Revisões

| Revisão | Descrição |
|---------|-----------|
| A | Consolidação visual e Module Registry |
| B | Core Organizacional (Organizações, Setores, Usuários) |
| C | Integração Analytics ↔ Core; navegação Core × Apps × Marketplace |
| **D** | Higienização arquitetural; Charter versionada; componentes globais no Core |
| **E** | Infraestrutura Supabase; singleton oficial; camada `infrastructure/supabase` |
| **F** | Persistência Core; repositories; domínio; `OrganizationActiveContext` |
| **G** | Autenticação real; Supabase Auth → Core User; sessão global |
| **H** | RLS PostgreSQL; isolamento multi-tenant; `auth_user_id` no Core User |
| **I** | Production hardening; auditoria; observabilidade; índices; seeds |
| **J** | Observabilidade operacional; health checks; timeline; diagnóstico consolidado |
| **K** | Production readiness gate; RLS hardening; sync contexts; sessão resiliente |

---

*Documento oficial do repositório HardyOS Core.*
