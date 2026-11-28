-- Comodín de racha: un día sin jugar no rompe la racha si hay comodín.
-- Se gana uno cada 7 días seguidos (máximo 2).
alter table public.profiles
  add column if not exists streak_freezes integer not null default 0
    check (streak_freezes between 0 and 2),
  add column if not exists streak_freeze_used_on date;

create or replace function public._finish_game(p_game bigint) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_game games%rowtype;
  v_p    profiles%rowtype;
begin
  update games set finished_at = now() where id = p_game returning * into v_game;
  select * into v_p from profiles where id = v_game.user_id for update;
  if not found then
    return;    -- invitado: sin racha hasta que cree cuenta
  end if;

  if v_p.last_played_date = v_game.challenge_date then
    return;
  elsif v_p.last_played_date = v_game.challenge_date - 1 then
    v_p.streak_current := v_p.streak_current + 1;
  elsif v_p.last_played_date = v_game.challenge_date - 2 and v_p.streak_freezes > 0 then
    -- Un día sin jugar, cubierto por un comodín de racha.
    v_p.streak_current := v_p.streak_current + 1;
    v_p.streak_freezes := v_p.streak_freezes - 1;
    v_p.streak_freeze_used_on := v_game.challenge_date - 1;
  else
    if v_p.streak_current > 1 then
      v_p.streak_lost    := v_p.streak_current;
      v_p.streak_lost_on := v_game.challenge_date;
    end if;
    v_p.streak_current := 1;
  end if;

  -- Cada 7 días seguidos se gana un comodín (máximo 2).
  if v_p.streak_current > 0 and v_p.streak_current % 7 = 0 then
    v_p.streak_freezes := least(2, v_p.streak_freezes + 1);
  end if;

  update profiles set
    streak_freezes        = v_p.streak_freezes,
    streak_freeze_used_on = v_p.streak_freeze_used_on,
    streak_current   = v_p.streak_current,
    streak_best      = greatest(v_p.streak_best, v_p.streak_current),
    streak_lost      = v_p.streak_lost,
    streak_lost_on   = v_p.streak_lost_on,
    last_played_date = v_game.challenge_date
  where id = v_p.id;
end $$;

create or replace function public._profile_json(p_uid uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'alias',            p.alias,
    'country_code',     p.country_code,
    'country_name',     jsonb_build_object('es', co.name_es, 'en', co.name_en),
    'city_id',          p.city_id,
    'city_name',        ci.name,
    'birth_year',       p.birth_year,
    'is_minor',         p.birth_year > extract(year from _today())::integer - _cfg_int('minor_age'),
    'auth_method',      p.auth_method,
    'streak_current',   case when p.last_played_date >= _today() - 1
                              or (p.last_played_date = _today() - 2 and p.streak_freezes > 0)
                            then p.streak_current else 0 end,
    'streak_freezes',   p.streak_freezes,
    'streak_freeze_used_on', p.streak_freeze_used_on,
    'streak_best',      p.streak_best,
    'last_played_date', p.last_played_date,
    'can_restore_streak',
        p.streak_lost is not null
        and p.streak_lost_on = p.last_played_date
        and p.last_played_date >= _today() - 1
        and (p.last_streak_restore is null
             or p.last_streak_restore <= _today() - _cfg_int('streak_restore_days')),
    'streak_lost',      p.streak_lost,
    'location_change_available_on',
        coalesce((p.location_changed_at at time zone 'utc')::date
                 + _cfg_int('location_change_days'), _today()),
    'created_at',       p.created_at
  )
  from profiles p
  join countries co on co.code = p.country_code
  join cities ci on ci.id = p.city_id
  where p.id = p_uid
$$;
