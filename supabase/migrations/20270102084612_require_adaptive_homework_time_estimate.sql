create or replace function private.guard_curriculum_homework_publication()
returns trigger language plpgsql set search_path=''
as $function$
begin
  if new.status='published' and old.status is distinct from new.status then
    if new.estimated_minutes is null then
      raise exception 'Set the expected homework completion time before publishing this adaptive homework set.';
    end if;
    if not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='foundation')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='grade_level')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='advanced') then
      raise exception 'Homework needs at least one task at each of the three difficulty levels before publication.';
    end if;
    if not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.task_type='concept_recall')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.task_type='fluency_practice')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.task_type='application')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.task_type='reasoning_challenge') then
      raise exception 'Mixed homework must include concept recall, fluency, application and reasoning/challenge tasks.';
    end if;
    if exists(select 1 from public.curriculum_homework_items i left join public.curriculum_homework_solutions s on s.item_id=i.id where i.homework_set_id=new.id and s.item_id is null) then
      raise exception 'Every homework task must have a worked solution before the set can be published.';
    end if;
  end if;
  return new;
end
$function$;