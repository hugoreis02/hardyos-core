-- HardyOS — Development seed (Fase 6.6)
-- Ambiente: development
-- NÃO executar em production.
--
-- Uso: supabase db seed -- db reset com seed path configurado
-- Ou executar manualmente após migrations em ambiente dev.

-- Este seed referencia dados mock equivalentes (MIMEG / Hardytech).
-- IDs fixos facilitam testes locais. auth_user_id deve ser vinculado no login.

-- Exemplo de organizações (substituir UUIDs após deploy inicial se necessário):
-- insert into organizations (id, type, document, name, trade_name, status) values
--   ('00000000-0000-4000-8000-000000000001', 'pj', '12.345.678/0001-90', 'MIMEG Indústria Ltda', 'MIMEG', 'active'),
--   ('00000000-0000-4000-8000-000000000002', 'pj', '98.765.432/0001-10', 'Hardytech Tecnologia Ltda', 'Hardytech', 'active');

-- Em development, preferir mock datasource Flutter (sem Supabase configurado)
-- ou popular via scripts após criar usuários Auth reais.

select 'development seed placeholder — use mock datasource ou SQL manual pós-auth' as notice;
