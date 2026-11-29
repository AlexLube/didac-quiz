-- Vista de profesor: resumen de la última semana de una liga para su creador.
create or replace function public.league_class_report(p_league bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_rows jsonb;
begin
  if (select owner_id from leagues where id = p_league) is distinct from v_uid then
    raise exception 'not_league_owner';
  end if;
  select coalesce(jsonb_agg(r order by (r ->> 'days_week')::int desc, r ->> 'alias'), '[]'::jsonb) into v_rows
  from (
    select jsonb_build_object(
      'alias', p.alias,
      'is_owner', m.user_id = v_uid,
      'played_today', exists (select 1 from games g where g.user_id = m.user_id
                                and g.challenge_date = _today() and g.finished_at is not null),
      'days_week', (select count(*) from games g where g.user_id = m.user_id and g.finished_at is not null
                      and g.challenge_date > _today() - 7),
      'accuracy', (select round(100.0 * avg(a.correct::int))::int
                     from games g join game_answers a on a.game_id = g.id
                    where g.user_id = m.user_id and g.finished_at is not null
                      and g.challenge_date > _today() - 7 and a.correct is not null),
      'last_played', (select max(g.challenge_date) from games g
                       where g.user_id = m.user_id and g.finished_at is not null)
    ) as r
    from league_members m join profiles p on p.id = m.user_id
    where m.league_id = p_league) s;
  return jsonb_build_object(
    'date', _today(),
    'members', v_rows,
    'total', jsonb_array_length(v_rows),
    'played_today', (select count(*) from jsonb_array_elements(v_rows) e where (e ->> 'played_today')::boolean),
    'avg_accuracy', (select round(avg((e ->> 'accuracy')::numeric))::int
                       from jsonb_array_elements(v_rows) e where e ->> 'accuracy' is not null));
end $$;
grant execute on function public.league_class_report(bigint) to authenticated;
