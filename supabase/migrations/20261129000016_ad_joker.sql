-- Comodín extra viendo un anuncio: hasta 3 por semana.
create table if not exists public.joker_bonus (
  user_id uuid not null references auth.users(id) on delete cascade,
  week    date not null,
  n       integer not null default 0 check (n between 0 and 3),
  primary key (user_id, week)
);
alter table public.joker_bonus enable row level security;
revoke all on public.joker_bonus from anon, authenticated;

create or replace function public._jokers_left(p_uid uuid) returns integer
language sql stable security definer set search_path = public as $$
  select greatest(
    _cfg_int('jokers_per_week')
      + coalesce((select b.n from joker_bonus b
                   where b.user_id = p_uid and b.week = date_trunc('week', _today())::date), 0)
      - (select count(*)::integer
           from game_answers a
           join games g on g.id = a.game_id
          where g.user_id = p_uid
            and a.joker_used
            and g.challenge_date >= date_trunc('week', _today())::date),
    0)
$$;

create or replace function public.grant_ad_joker() returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_n integer;
begin
  insert into joker_bonus (user_id, week, n) values (v_uid, date_trunc('week', _today())::date, 1)
    on conflict (user_id, week) do update set n = least(joker_bonus.n + 1, 3)
    returning n into v_n;
  return jsonb_build_object('jokers_left', _jokers_left(v_uid), 'bonus_used', v_n);
end $$;
grant execute on function public.grant_ad_joker() to authenticated;
