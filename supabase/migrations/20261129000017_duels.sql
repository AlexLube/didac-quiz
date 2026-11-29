-- Duelos directos: retas a otro jugador a superarte en el reto de hoy.
create table if not exists public.duels (
  id             bigserial primary key,
  challenger_id  uuid not null references auth.users(id) on delete cascade,
  opponent_id    uuid not null references auth.users(id) on delete cascade,
  challenge_date date not null,
  declined       boolean not null default false,
  created_at     timestamptz not null default now(),
  check (challenger_id <> opponent_id),
  unique (challenger_id, opponent_id, challenge_date)
);
create index if not exists duels_opponent_idx on public.duels (opponent_id, challenge_date);
alter table public.duels enable row level security;
revoke all on public.duels from anon, authenticated;

create or replace function public.create_duel(p_alias text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_opp uuid; v_id bigint;
begin
  select id into v_opp from profiles where lower(alias) = lower(trim(p_alias));
  if v_opp is null then raise exception 'player_not_found'; end if;
  if v_opp = v_uid then raise exception 'duel_self'; end if;
  if not exists (select 1 from profiles where id = v_uid) then raise exception 'profile_required'; end if;
  if not exists (select 1 from challenges where challenge_date = _today()) then
    raise exception 'no_challenge_today';
  end if;
  if (select count(*) from duels where challenger_id = v_uid and challenge_date = _today()) >= 5 then
    raise exception 'too_many_duels';
  end if;
  insert into duels (challenger_id, opponent_id, challenge_date)
    values (v_uid, v_opp, _today())
    on conflict (challenger_id, opponent_id, challenge_date) do update set declined = false
    returning id into v_id;
  return jsonb_build_object('id', v_id);
end $$;

create or replace function public.decline_duel(p_id bigint) returns void
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user();
begin
  update duels set declined = true where id = p_id and opponent_id = v_uid;
end $$;

-- Mis duelos recientes. El resultado del rival solo se ve cuando los dos habéis terminado.
create or replace function public.my_duels() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v_uid uuid := _require_user();
begin
  return coalesce((
    select jsonb_agg(row order by (row ->> 'date') desc, (row ->> 'id')::bigint desc) from (
      select jsonb_build_object(
        'id', d.id,
        'date', d.challenge_date,
        'incoming', d.opponent_id = v_uid,
        'rival', p.alias,
        'declined', d.declined,
        'my_done', gm.finished_at is not null,
        'rival_done', gr.finished_at is not null,
        'my_points', case when gm.finished_at is not null and gr.finished_at is not null then gm.total_points end,
        'rival_points', case when gm.finished_at is not null and gr.finished_at is not null then gr.total_points end,
        'result', case
          when gm.finished_at is null or gr.finished_at is null then
            case when d.challenge_date < _today() then 'expired' else 'pending' end
          when gm.total_points > gr.total_points then 'won'
          when gm.total_points < gr.total_points then 'lost'
          when gm.total_ms < gr.total_ms then 'won'
          when gm.total_ms > gr.total_ms then 'lost'
          else 'tie' end
      ) as row
      from duels d
      join profiles p on p.id = case when d.challenger_id = v_uid then d.opponent_id else d.challenger_id end
      left join games gm on gm.user_id = v_uid and gm.challenge_date = d.challenge_date
      left join games gr on gr.user_id = p.id and gr.challenge_date = d.challenge_date
      where (d.challenger_id = v_uid or d.opponent_id = v_uid)
        and d.challenge_date >= _today() - 14
        and not (d.declined and d.opponent_id = v_uid)
      limit 30) s), '[]'::jsonb);
end $$;

grant execute on function public.create_duel(text)  to authenticated;
grant execute on function public.decline_duel(bigint) to authenticated;
grant execute on function public.my_duels()          to authenticated;
