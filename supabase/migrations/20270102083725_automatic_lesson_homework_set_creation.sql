create or replace function private.create_homework_set_for_lesson()
returns trigger language plpgsql set search_path=''
as $function$
begin
  if new.homework_required then
    insert into public.curriculum_homework_sets(lesson_id,title,instructions,time_mode,created_by)
    values(new.id,new.title||' — Homework',
      'Complete the questions selected by your tutor. Show your working and explain your reasoning where requested.',
      coalesce(new.homework_minutes_mode,'adaptive'),new.created_by)
    on conflict(lesson_id) do nothing;
  end if;
  return new;
end
$function$;
create trigger curriculum_lesson_homework_seed after insert on public.curriculum_lessons
for each row execute function private.create_homework_set_for_lesson();

insert into public.curriculum_homework_sets(lesson_id,title,time_mode,created_by)
select l.id,l.title||' — Homework',l.homework_minutes_mode,l.created_by
from public.curriculum_lessons l
join public.curriculum_topics t on t.id=l.topic_id
join public.curriculum_units u on u.id=t.unit_id
join public.curricula c on c.id=u.curriculum_id
where c.code='US-CCSS-MATH-G6-STARTER-2027' and l.homework_required
on conflict(lesson_id) do nothing;

update public.curriculum_policy_settings
set updated_by=(select id from public.profiles where role='admin' order by created_at limit 1),updated_at=now()
where id='default';