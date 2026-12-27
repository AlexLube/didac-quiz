-- «La moviola» v2: mazo propio con temáticas y pistas, partida diaria con ranking
-- y modo tele (salas con código).

create table if not exists public.moviola_cards (
  qid         text primary key,
  image_url   text not null,
  attribution text not null default '',
  title       jsonb not null,
  year        smallint not null,
  tags        text[] not null default '{}',   -- all, 80s, 90s, spain, animation, horror, awards, family
  hints       jsonb not null default '{}',    -- {"director": "...", "cast": "...", "audio": "..."}
  trailer     jsonb
);
alter table public.moviola_cards enable row level security;
revoke all on public.moviola_cards from anon, authenticated;

-- Películas que salen en el reto de hoy o en uno futuro: no se enseñan.
create or replace function public._moviola_reserved() returns setof text
language sql stable security definer set search_path = public as $$
  select distinct e
    from challenges c
    join questions q on q.id = any(c.question_ids)
    cross join lateral unnest(q.entity_ids) e
   where c.challenge_date >= _today()
$$;
revoke execute on function public._moviola_reserved() from public, anon, authenticated;

create or replace function public._moviola_json(c moviola_cards) returns jsonb
language sql immutable as $$
  select jsonb_build_object('image_url', c.image_url, 'attribution', c.attribution, 'title', c.title,
                            'year', c.year, 'hints', c.hints, 'trailer', c.trailer)
$$;

-- Mazo por temática. Mientras no se haya generado el mazo propio, «all» sale de
-- los fotogramas de las preguntas (como en la primera versión).
drop function if exists public.moviola_deck(integer);
create or replace function public.moviola_deck(p_n integer default 60, p_theme text default 'all') returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare v_n int := greatest(10, least(coalesce(p_n, 60), 80)); v_out jsonb;
begin
  perform _require_user();
  select coalesce(jsonb_agg(_moviola_json(d)), '[]'::jsonb) into v_out from (
    select * from moviola_cards m
     where p_theme = any(m.tags) and m.qid not in (select _moviola_reserved())
     order by random() limit v_n) d;
  if jsonb_array_length(v_out) > 0 or p_theme <> 'all' then return v_out; end if;
  return (
    with stills as (
      select distinct on (q.entity_ids[1])
             q.entity_ids[1] as qid, q.image_url, q.image_attribution,
             q.options -> (q.answer #>> '{}')::int as title,
             coalesce((select min(t.year) from film_titles t where t.qid = q.entity_ids[1]),
                      substring(q.explanation ->> 'es' from '\((\d{4})\)')::smallint) as year
        from questions q
       where q.active and q.topic = 'still' and q.image_url is not null
         and q.format in ('image_choice', 'image_reveal')
         and q.entity_ids[1] not in (select _moviola_reserved())
       order by q.entity_ids[1], random()
    ),
    deck as (select * from stills where year is not null order by random() limit v_n)
    select coalesce(jsonb_agg(jsonb_build_object(
             'image_url', d.image_url, 'attribution', d.image_attribution, 'title', d.title, 'year', d.year,
             'trailer', (select q.extra from questions q
                          where q.active and q.format = 'video'
                            and q.topic in ('trailer_director', 'trailer_year')
                            and d.qid = any(q.entity_ids) and q.extra ? 'youtube' limit 1))
           order by random()), '[]'::jsonb)
      from deck d);
end $$;

-- ---------------------------------------------------------------------------
-- Moviola diaria: las mismas 10 cartas para todos; el servidor guarda los años.
-- ---------------------------------------------------------------------------
create table if not exists public.moviola_days (
  play_date date primary key,
  cards     text[] not null                    -- 1 inicial + 10 en juego
);
create table if not exists public.moviola_plays (
  user_id     uuid not null references auth.users(id) on delete cascade,
  play_date   date not null,
  results     boolean[] not null default '{}',
  started_at  timestamptz not null default now(),
  finished_at timestamptz,
  elapsed_ms  integer,
  primary key (user_id, play_date)
);
alter table public.moviola_days enable row level security;
alter table public.moviola_plays enable row level security;
revoke all on public.moviola_days, public.moviola_plays from anon, authenticated;

create or replace function public._moviola_day() returns text[]
language plpgsql security definer set search_path = public as $$
declare v text[];
begin
  select cards into v from moviola_days where play_date = _today();
  if v is null then
    select array_agg(qid) into v from (
      select qid from moviola_cards
       where qid not in (select _moviola_reserved())
       order by md5(qid || _today()::text) limit 11) s;
    if coalesce(cardinality(v), 0) < 11 then return null; end if;
    insert into moviola_days values (_today(), v) on conflict do nothing;
    select cards into v from moviola_days where play_date = _today();
  end if;
  return v;
end $$;

create or replace function public._moviola_daily_state(p_uid uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_cards text[] := _moviola_day(); v_p moviola_plays%rowtype; v_done int; v_cur moviola_cards%rowtype;
begin
  if v_cards is null then return jsonb_build_object('available', false); end if;
  select * into v_p from moviola_plays where user_id = p_uid and play_date = _today();
  v_done := coalesce(cardinality(v_p.results), 0);
  if v_done < 10 then select * into v_cur from moviola_cards where qid = v_cards[v_done + 2]; end if;
  return jsonb_build_object(
    'available', true,
    'date', _today(),
    'results', to_jsonb(coalesce(v_p.results, '{}'::boolean[])),
    'finished', v_done >= 10,
    'line', (select coalesce(jsonb_agg(jsonb_build_object('title', m.title, 'year', m.year) order by m.year, u.o), '[]'::jsonb)
               from unnest(v_cards[1:v_done + 1]) with ordinality u(qid, o) join moviola_cards m on m.qid = u.qid),
    'current', case when v_done < 10 then
                 jsonb_build_object('image_url', v_cur.image_url, 'attribution', v_cur.attribution) end,
    'ranking', (select coalesce(jsonb_agg(jsonb_build_object('alias', r.alias, 'score', r.score,
                        'ms', r.elapsed_ms, 'me', r.user_id = p_uid) order by r.pos), '[]'::jsonb)
                  from (select p.alias, mp.user_id, mp.elapsed_ms,
                               (select count(*) from unnest(mp.results) x where x) as score,
                               row_number() over (order by (select count(*) from unnest(mp.results) x where x) desc,
                                                           mp.elapsed_ms) as pos
                          from moviola_plays mp join profiles p on p.id = mp.user_id
                         where mp.play_date = _today() and mp.finished_at is not null) r
                 where r.pos <= 20 or r.user_id = p_uid)
  );
end $$;

create or replace function public.moviola_daily() returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  return _moviola_daily_state(_require_user());
end $$;

-- p_slot: hueco elegido (0 = antes de la primera). p_position: carta que se coloca (0..9).
create or replace function public.moviola_daily_place(p_position integer, p_slot integer) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := _require_user(); v_cards text[] := _moviola_day(); v_p moviola_plays%rowtype;
  v_done int; v_year int; v_line int[]; v_ok boolean;
begin
  if v_cards is null then raise exception 'no_challenge_today'; end if;
  insert into moviola_plays (user_id, play_date) values (v_uid, _today()) on conflict do nothing;
  select * into v_p from moviola_plays where user_id = v_uid and play_date = _today() for update;
  v_done := cardinality(v_p.results);
  if v_done >= 10 or p_position is distinct from v_done then raise exception 'wrong_position'; end if;
  select year into v_year from moviola_cards where qid = v_cards[v_done + 2];
  select array_agg(m.year order by m.year) into v_line
    from unnest(v_cards[1:v_done + 1]) u(qid) join moviola_cards m on m.qid = u.qid;
  if p_slot is null or p_slot < 0 or p_slot > cardinality(v_line) then raise exception 'invalid_guess'; end if;
  v_ok := (p_slot = 0 or v_line[p_slot] <= v_year)
      and (p_slot = cardinality(v_line) or v_year <= v_line[p_slot + 1]);
  update moviola_plays
     set results = results || v_ok,
         finished_at = case when v_done = 9 then now() end,
         elapsed_ms = case when v_done = 9 then (extract(epoch from now() - started_at) * 1000)::int end
   where user_id = v_uid and play_date = _today();
  return _moviola_daily_state(v_uid) || jsonb_build_object('correct', v_ok);
end $$;

-- ---------------------------------------------------------------------------
-- Modo tele: la sala se crea en la pantalla grande y cada móvil entra con el código.
-- ---------------------------------------------------------------------------
create table if not exists public.moviola_rooms (
  code       text primary key,
  host       uuid not null references auth.users(id) on delete cascade,
  target     smallint not null,
  deck       text[] not null,                   -- cartas por robar
  current    text,
  round      integer not null default 0,        -- 0 = esperando jugadores
  revealed   boolean not null default false,
  over       boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.moviola_room_players (
  code      text not null references public.moviola_rooms(code) on delete cascade,
  user_id   uuid not null references auth.users(id) on delete cascade,
  name      text not null,
  line      text[] not null default '{}',
  slot      integer,
  correct   boolean,
  joined_at timestamptz not null default now(),
  primary key (code, user_id)
);
alter table public.moviola_rooms enable row level security;
alter table public.moviola_room_players enable row level security;
revoke all on public.moviola_rooms, public.moviola_room_players from anon, authenticated;

create or replace function public.moviola_room_state(p_code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_r moviola_rooms%rowtype; v_me moviola_room_players%rowtype;
        v_c moviola_cards%rowtype;
begin
  select * into v_r from moviola_rooms where code = upper(p_code);
  if not found then raise exception 'room_not_found'; end if;
  select * into v_me from moviola_room_players where code = v_r.code and user_id = v_uid;
  if v_r.host <> v_uid and v_me.user_id is null then raise exception 'room_not_found'; end if;
  select * into v_c from moviola_cards where qid = v_r.current;
  return jsonb_build_object(
    'code', v_r.code, 'host', v_r.host = v_uid, 'target', v_r.target, 'round', v_r.round,
    'revealed', v_r.revealed, 'over', v_r.over,
    'card', case when v_r.current is not null then
              jsonb_build_object('image_url', v_c.image_url, 'attribution', v_c.attribution)
              || case when v_r.revealed then jsonb_build_object('title', v_c.title, 'year', v_c.year) else '{}'::jsonb end end,
    'players', (select coalesce(jsonb_agg(jsonb_build_object(
                  'name', p.name, 'cards', cardinality(p.line), 'answered', p.slot is not null,
                  'correct', case when v_r.revealed then p.correct end) order by p.joined_at), '[]'::jsonb)
                  from moviola_room_players p where p.code = v_r.code),
    'me', case when v_me.user_id is not null then jsonb_build_object(
            'name', v_me.name, 'answered', v_me.slot is not null,
            'correct', case when v_r.revealed then v_me.correct end,
            'line', (select coalesce(jsonb_agg(jsonb_build_object('title', m.title, 'year', m.year) order by m.year), '[]'::jsonb)
                       from unnest(v_me.line) u(qid) join moviola_cards m on m.qid = u.qid)) end);
end $$;

create or replace function public.moviola_room_create(p_theme text default 'all', p_target integer default 7) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_code text; v_deck text[];
begin
  delete from moviola_rooms where created_at < now() - interval '6 hours' or host = v_uid;
  select array_agg(qid) into v_deck from (
    select qid from moviola_cards
     where p_theme = any(tags) and qid not in (select _moviola_reserved())
     order by random() limit 80) s;
  if coalesce(cardinality(v_deck), 0) < 20 then raise exception 'few_cards'; end if;
  loop
    select string_agg(substr('ABCDEFGHJKMNPQRSTUVWXYZ', 1 + floor(random() * 23)::int, 1), '')
      into v_code from generate_series(1, 4);
    exit when not exists (select 1 from moviola_rooms where code = v_code);
  end loop;
  insert into moviola_rooms (code, host, target, deck)
  values (v_code, v_uid, greatest(3, least(coalesce(p_target, 7), 10)), v_deck);
  return moviola_room_state(v_code);
end $$;

create or replace function public.moviola_room_join(p_code text, p_name text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_r moviola_rooms%rowtype; v_card text;
        v_name text := left(trim(coalesce(p_name, '')), 16);
begin
  select * into v_r from moviola_rooms where code = upper(trim(p_code)) for update;
  if not found then raise exception 'room_not_found'; end if;
  if exists (select 1 from moviola_room_players where code = v_r.code and user_id = v_uid) then
    return moviola_room_state(v_r.code);
  end if;
  if v_r.round > 0 then raise exception 'room_started'; end if;
  if char_length(v_name) < 1 then raise exception 'invalid_guess'; end if;
  if (select count(*) from moviola_room_players where code = v_r.code) >= 10 then raise exception 'room_full'; end if;
  v_card := v_r.deck[1];
  update moviola_rooms set deck = deck[2:] where code = v_r.code;
  insert into moviola_room_players (code, user_id, name, line) values (v_r.code, v_uid, v_name, array[v_card]);
  return moviola_room_state(v_r.code);
end $$;

create or replace function public.moviola_room_answer(p_code text, p_round integer, p_slot integer) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_r moviola_rooms%rowtype;
begin
  select * into v_r from moviola_rooms where code = upper(p_code) for update;
  if not found then raise exception 'room_not_found'; end if;
  if v_r.round <> p_round or v_r.revealed or v_r.over then raise exception 'wrong_position'; end if;
  update moviola_room_players set slot = p_slot
   where code = v_r.code and user_id = v_uid and p_slot between 0 and cardinality(line);
  return moviola_room_state(v_r.code);
end $$;

-- Un solo botón en la tele: empezar, destapar o pasar a la siguiente.
create or replace function public.moviola_room_advance(p_code text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare v_uid uuid := _require_user(); v_r moviola_rooms%rowtype; v_year int; p record;
        v_line int[]; v_ok boolean;
begin
  select * into v_r from moviola_rooms where code = upper(p_code) for update;
  if not found or v_r.host <> v_uid then raise exception 'room_not_found'; end if;
  if v_r.over then return moviola_room_state(v_r.code); end if;
  if v_r.round > 0 and not v_r.revealed then
    select year into v_year from moviola_cards where qid = v_r.current;
    for p in select * from moviola_room_players where code = v_r.code loop
      select array_agg(m.year order by m.year) into v_line
        from unnest(p.line) u(qid) join moviola_cards m on m.qid = u.qid;
      v_ok := p.slot is not null
          and (p.slot = 0 or v_line[p.slot] <= v_year)
          and (p.slot = cardinality(v_line) or v_year <= v_line[p.slot + 1]);
      update moviola_room_players
         set correct = v_ok, line = case when v_ok then line || v_r.current else line end
       where code = v_r.code and user_id = p.user_id;
    end loop;
    update moviola_rooms
       set revealed = true,
           over = cardinality(deck) = 0 or exists (select 1 from moviola_room_players x
                    where x.code = v_r.code and cardinality(x.line) >= v_r.target)
     where code = v_r.code;
  else
    if not exists (select 1 from moviola_room_players where code = v_r.code) then raise exception 'room_empty'; end if;
    update moviola_room_players set slot = null, correct = null where code = v_r.code;
    update moviola_rooms set current = deck[1], deck = deck[2:], round = round + 1, revealed = false
     where code = v_r.code;
  end if;
  return moviola_room_state(v_r.code);
end $$;

revoke execute on function public._moviola_day(), public._moviola_daily_state(uuid) from public, anon, authenticated;
do $$
declare f text;
begin
  foreach f in array array['moviola_deck(integer, text)', 'moviola_daily()', 'moviola_daily_place(integer, integer)',
      'moviola_room_state(text)', 'moviola_room_create(text, integer)', 'moviola_room_join(text, text)',
      'moviola_room_answer(text, integer, integer)', 'moviola_room_advance(text)'] loop
    execute format('revoke execute on function public.%s from public, anon', f);
    execute format('grant execute on function public.%s to authenticated', f);
  end loop;
end $$;
