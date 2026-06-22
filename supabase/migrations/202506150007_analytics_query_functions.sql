-- HardyOS — Hard Analytics query layer (Fase 7.2)
-- Funções de agregação com RLS via SECURITY INVOKER.

create or replace function public.analytics_events_by_type(p_org_id uuid)
returns table(event_type text, event_count bigint)
language sql
stable
security invoker
set search_path = public
as $$
  select event_type, count(*)::bigint as event_count
  from public.analytics_events
  where organization_id = p_org_id
  group by event_type
  order by event_count desc;
$$;

create or replace function public.analytics_events_daily_count(
  p_org_id uuid,
  p_days integer default 7
)
returns table(day date, event_count bigint)
language sql
stable
security invoker
set search_path = public
as $$
  with bounds as (
    select
      (current_date - greatest(p_days, 1) + 1)::date as start_day,
      current_date::date as end_day
  ),
  days as (
    select generate_series(
      (select start_day from bounds),
      (select end_day from bounds),
      interval '1 day'
    )::date as day
  )
  select
    d.day,
    coalesce(count(e.id), 0)::bigint as event_count
  from days d
  left join public.analytics_events e
    on e.organization_id = p_org_id
   and e.created_at::date = d.day
  group by d.day
  order by d.day;
$$;

grant execute on function public.analytics_events_by_type(uuid) to authenticated;
grant execute on function public.analytics_events_daily_count(uuid, integer) to authenticated;
