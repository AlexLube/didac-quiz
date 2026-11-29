-- Segundo juego diario: «Película misteriosa». Pistas que se van abriendo con
-- cada fallo; se reutilizan las preguntas de pistas progresivas (topic 'clues_prog').

create table if not exists public.mystery_days (
  play_date   date primary key,
  question_id bigint not null references public.questions(id)
);
alter table public.mystery_days enable row level security;
revoke all on public.mystery_days from anon, authenticated;

create table if not exists public.mystery_plays (
  user_id     uuid not null references auth.users(id) on delete cascade,
  play_date   date not null,
  guesses     text[] not null default '{}',
  solved      boolean not null default false,
  finished_at timestamptz,
  primary key (user_id, play_date)
);
alter table public.mystery_plays enable row level security;
revoke all on public.mystery_plays from anon, authenticated;

create or replace function public._mys_norm(p text) returns text
language sql immutable as $$
  select regexp_replace(
           translate(lower(coalesce(p, '')),
                     'áàäâãéèëêíìïîóòöôõúùüûñç', 'aaaaaeeeeiiiiooooouuuunc'),
           '[^a-z0-9]', '', 'g')
$$;

create or replace function public._mystery_question(p_date date) returns questions
language plpgsql security definer set search_path = public as $$
declare v_id bigint; v_q questions%rowtype;
begin
  select question_id into v_id from mystery_days where play_date = p_date;
  if v_id is null then
    select id into v_id from questions
     where active and topic = 'clues_prog' and jsonb_array_length(coalesce(extra -> 'clues', '[]'::jsonb)) >= 4
     order by md5(id::text || p_date::text) limit 1;
    if v_id is null then return null; end if;
    insert into mystery_days values (p_date, v_id) on conflict do nothing;
    select question_id into v_id from mystery_days where play_date = p_date;
  end if;
  select * into v_q from questions where id = v_id;
  return v_q;
end $$;

create or replace function public._mystery_state(p_uid uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_q questions%rowtype; v_p mystery_plays%rowtype;
  v_n int; v_att int; v_done boolean; v_shown int;
begin
  v_q := _mystery_question(_today());
  if v_q.id is null then return jsonb_build_object('available', false); end if;
  select * into v_p from mystery_plays where user_id = p_uid and play_date = _today();
  v_n := jsonb_array_length(v_q.extra -> 'clues');
  v_att := coalesce(cardinality(v_p.guesses), 0);
  v_done := v_p.finished_at is not null;
  v_shown := case when v_done then v_n else least(v_n, v_att + 1) end;
  return jsonb_build_object(
    'available', true,
    'date', _today(),
    'clues_total', v_n,
    'clues', (select coalesce(jsonb_agg(c order by o), '[]'::jsonb)
                from jsonb_array_elements(v_q.extra -> 'clues') with ordinality t(c, o) where o <= v_shown),
    'guesses', to_jsonb(coalesce(v_p.guesses, '{}'::text[])),
    'max_attempts', v_n,
    'finished', v_done,
    'solved', coalesce(v_p.solved, false),
    'stars', case when coalesce(v_p.solved, false) then v_n - v_att + 1 else 0 end,
    'answer', case when v_done then v_q.options -> (v_q.answer #>> '{}')::int end,
    'explanation', case when v_done then v_q.explanation end
  );
end $$;

create or replace function public.mystery_today() returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  return _mystery_state(_require_user());
end $$;

create or replace function public.mystery_guess(p_title text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_uid uuid := _require_user();
  v_q questions%rowtype; v_p mystery_plays%rowtype;
  v_opt jsonb; v_ok boolean; v_n int; v_att int;
begin
  if p_title is null or char_length(trim(p_title)) not between 1 and 120 then
    raise exception 'invalid_guess';
  end if;
  v_q := _mystery_question(_today());
  if v_q.id is null then raise exception 'no_challenge_today'; end if;
  insert into mystery_plays (user_id, play_date) values (v_uid, _today()) on conflict do nothing;
  select * into v_p from mystery_plays where user_id = v_uid and play_date = _today() for update;
  if v_p.finished_at is not null then return _mystery_state(v_uid); end if;
  v_n := jsonb_array_length(v_q.extra -> 'clues');
  v_att := cardinality(v_p.guesses) + 1;
  v_opt := v_q.options -> (v_q.answer #>> '{}')::int;
  v_ok := _mys_norm(p_title) in (_mys_norm(v_opt ->> 'es'), _mys_norm(v_opt ->> 'en'));
  update mystery_plays
     set guesses = guesses || trim(p_title),
         solved = v_ok,
         finished_at = case when v_ok or v_att >= v_n then now() end
   where user_id = v_uid and play_date = _today();
  return _mystery_state(v_uid);
end $$;

-- Autocompletado: títulos conocidos (todas las opciones de las preguntas de pistas).
create or replace function public.mystery_search(p_q text) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare v_n text := _mys_norm(p_q);
begin
  perform _require_user();
  if char_length(v_n) < 2 then return '[]'::jsonb; end if;
  return coalesce((
    select jsonb_agg(t order by t) from (
      select distinct o ->> 'es' as t
        from questions q, jsonb_array_elements(q.options) o
       where q.active and q.topic = 'clues_prog' and _mys_norm(o ->> 'es') like '%' || v_n || '%'
       order by 1 limit 8) s), '[]'::jsonb);
end $$;

grant execute on function public.mystery_today()          to authenticated;
grant execute on function public.mystery_guess(text)      to authenticated;
grant execute on function public.mystery_search(text)     to authenticated;
