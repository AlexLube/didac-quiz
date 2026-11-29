-- La película misteriosa enlaza con la guía didáctica de DidacCine al terminar.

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
    'explanation', case when v_done then v_q.explanation end,
    'guide', case when v_done then _didacine_guide(v_q.entity_ids) end
  );
end $$;

