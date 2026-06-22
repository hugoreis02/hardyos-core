# HardyOS Supabase Seeds

Seeds isolados por ambiente (Fase 6.6). **Nunca** executar `development.sql` ou `demo.sql` em production.

| Arquivo | Ambiente | Conteúdo |
|---------|----------|----------|
| `production.sql` | Production | Vazio — zero mock |
| `development.sql` | Development | Placeholder — preferir mock Flutter |
| `demo.sql` | Demo/Staging | Placeholder multi-org pós-auth |

## Ordem de deploy

1. `supabase/migrations/202506150001_core_schema.sql`
2. `supabase/migrations/202506150002_core_rls.sql`
3. `supabase/migrations/202506150003_core_performance_indexes.sql`
4. `supabase/migrations/202506150004_core_audit_logs.sql`
5. Seed conforme ambiente

## Verificação RLS

```sql
SELECT tablename, rowsecurity FROM pg_tables
WHERE schemaname = 'public'
  AND tablename IN (
    'organizations', 'organization_units', 'users',
    'corporate_sectors', 'organization_memberships', 'core_audit_logs'
  );
```
