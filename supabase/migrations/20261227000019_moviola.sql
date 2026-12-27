-- «La moviola»: juego de fiesta en el que se ordenan fotogramas por año de estreno.
-- Reparte un mazo sacado de las preguntas de fotograma ya publicadas, sin usar
-- ninguna película que salga en el reto de hoy o en uno futuro (sería destriparlo).

create or replace function public.moviola_deck(p_n integer default 60) returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare v_n int := greatest(10, least(coalesce(p_n, 60), 80));
begin
  perform _require_user();
  return (
    with reserved as (
      select distinct e as qid
        from challenges c
        join questions q on q.id = any(c.question_ids)
        cross join lateral unnest(q.entity_ids) e
       where c.challenge_date >= _today()
    ),
    stills as (
      -- Una carta por película
      select distinct on (q.entity_ids[1])
             q.entity_ids[1] as qid,
             q.image_url,
             q.image_attribution,
             q.options -> (q.answer #>> '{}')::int as title,
             coalesce(
               (select min(t.year) from film_titles t where t.qid = q.entity_ids[1]),
               substring(q.explanation ->> 'es' from '\((\d{4})\)')::smallint) as year
        from questions q
       where q.active and q.topic = 'still' and q.image_url is not null
         and q.format in ('image_choice', 'image_reveal')
         and not exists (select 1 from reserved r where r.qid = q.entity_ids[1])
       order by q.entity_ids[1], random()
    ),
    deck as (
      select * from stills where year is not null order by random() limit v_n
    )
    select coalesce(jsonb_agg(jsonb_build_object(
             'image_url', d.image_url,
             'attribution', d.image_attribution,
             'title', d.title,
             'year', d.year,
             'trailer', (select q.extra
                           from questions q
                          where q.active and q.format = 'video'
                            and q.topic in ('trailer_director', 'trailer_year')
                            and d.qid = any(q.entity_ids)
                            and q.extra ? 'youtube'
                          limit 1)
           ) order by random()), '[]'::jsonb)
      from deck d);
end $$;

revoke execute on function public.moviola_deck(integer) from public, anon;
grant execute on function public.moviola_deck(integer) to authenticated;
