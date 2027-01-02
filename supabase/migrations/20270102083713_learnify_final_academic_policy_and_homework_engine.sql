alter table public.curriculum_policy_settings
  add column if not exists instruction_depth text not null default 'deep' check (instruction_depth in ('standard','deep','exam','advanced')),
  add column if not exists topic_pacing_policy text not null default 'flexible' check (topic_pacing_policy in ('one_class','flexible','fixed')),
  add column if not exists homework_policy text not null default 'adaptive' check (homework_policy in ('fixed','adaptive')),
  add column if not exists homework_required_after_each_class boolean not null default true,
  add column if not exists homework_format text not null default 'mixed' check (homework_format in ('practice','mixed','application','exam_style')),
  add column if not exists homework_task_mix text[] not null default array['concept_recall','fluency_practice','application','reasoning_challenge']::text[],
  add column if not exists homework_minutes_guidance text not null default 'Set expected completion time for each lesson based on learner age and grade, topic complexity, cognitive load and demonstrated mastery; do not impose one fixed duration across all lessons.',
  add column if not exists answer_key_release_policy text not null default 'after_submission' check (answer_key_release_policy in ('teacher_only','after_submission','immediate')),
  add column if not exists assessment_rhythm text not null default 'both' check (assessment_rhythm in ('lesson_only','topic_only','both','formal_only')),
  add column if not exists assessment_components text[] not null default array['lesson_understanding_check','topic_test','unit_test']::text[],
  add column if not exists differentiation_model text not null default 'three_levels' check (differentiation_model in ('grade_only','three_levels','adaptive')),
  add column if not exists differentiation_bands text[] not null default array['foundation','grade_level','advanced']::text[],
  add column if not exists curriculum_alignment text not null default 'aligned_plus' check (curriculum_alignment in ('strict','aligned_plus','beyond')),
  add column if not exists tutor_guide_detail text not null default 'detailed' check (tutor_guide_detail in ('brief','detailed','scripted'));

update public.curriculum_policy_settings
set instruction_depth='deep', topic_pacing_policy='flexible', homework_policy='adaptive',
    homework_required_after_each_class=true, homework_format='mixed',
    homework_task_mix=array['concept_recall','fluency_practice','application','reasoning_challenge']::text[],
    homework_minutes_guidance='Set expected completion time for each lesson based on learner age and grade, topic complexity, cognitive load and demonstrated mastery; do not impose one fixed duration across all lessons.',
    answer_key_release_policy='after_submission', assessment_rhythm='both',
    assessment_components=array['lesson_understanding_check','topic_test','unit_test']::text[],
    differentiation_model='three_levels', differentiation_bands=array['foundation','grade_level','advanced']::text[],
    curriculum_alignment='aligned_plus', tutor_guide_detail='detailed',
    policy_notes='Final owner-approved Learnify academic policy: deep mastery, flexible multi-class pacing, adaptive homework after every class, mixed homework tasks, worked solutions released after submission, lesson checks plus topic and unit tests, three differentiated levels, aligned-plus curriculum coverage, and detailed tutor guides.',
    updated_at=now()
where id='default';

alter table public.curriculum_lessons
  add column if not exists homework_required boolean not null default true,
  add column if not exists homework_minutes_mode text not null default 'adaptive' check (homework_minutes_mode in ('fixed','adaptive')),
  add column if not exists homework_estimated_minutes integer check (homework_estimated_minutes is null or homework_estimated_minutes between 1 and 180),
  add column if not exists homework_brief text;

update public.curriculum_lessons
set homework_required=true,
    homework_minutes_mode='adaptive',
    homework_brief=coalesce(homework_brief,'Provide a mixed, differentiated homework assignment linked to this lesson. Set an appropriate completion time based on learner age, topic complexity and demonstrated mastery.')
where topic_id in (
  select t.id from public.curriculum_topics t
  join public.curriculum_units u on u.id=t.unit_id
  join public.curricula c on c.id=u.curriculum_id
  where c.code='US-CCSS-MATH-G6-STARTER-2027'
);

create table public.curriculum_homework_sets (
  id uuid primary key default gen_random_uuid(),
  lesson_id uuid not null unique references public.curriculum_lessons(id) on delete cascade,
  title text not null,
  instructions text not null default 'Complete the questions selected by your tutor. Show your working and explain your reasoning where requested.',
  estimated_minutes integer check (estimated_minutes is null or estimated_minutes between 1 and 180),
  time_mode text not null default 'adaptive' check (time_mode in ('fixed','adaptive')),
  task_mix text[] not null default array['concept_recall','fluency_practice','application','reasoning_challenge']::text[],
  difficulty_bands text[] not null default array['foundation','grade_level','advanced']::text[],
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_homework_items (
  id uuid primary key default gen_random_uuid(),
  homework_set_id uuid not null references public.curriculum_homework_sets(id) on delete cascade,
  sequence_no integer not null check (sequence_no > 0),
  difficulty_band text not null check (difficulty_band in ('foundation','grade_level','advanced')),
  task_type text not null check (task_type in ('concept_recall','fluency_practice','application','reasoning_challenge')),
  response_type text not null default 'written' check (response_type in ('numeric','short_answer','multiple_choice','multi_part','extended_response','written')),
  prompt jsonb not null,
  marks numeric(8,2) not null default 1 check (marks >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (homework_set_id, sequence_no)
);
create table public.curriculum_homework_solutions (
  item_id uuid primary key references public.curriculum_homework_items(id) on delete cascade,
  correct_answer jsonb,
  worked_solution text not null,
  marking_criteria jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.assignments
  add column if not exists curriculum_homework_set_id uuid references public.curriculum_homework_sets(id) on delete set null,
  add column if not exists homework_difficulty_band text not null default 'grade_level' check (homework_difficulty_band in ('foundation','grade_level','advanced','mixed'));

create index curriculum_homework_items_set_band_idx on public.curriculum_homework_items(homework_set_id,difficulty_band,sequence_no);
create index assignments_homework_set_student_idx on public.assignments(curriculum_homework_set_id,student_id);

alter table public.curriculum_homework_sets enable row level security;
alter table public.curriculum_homework_items enable row level security;
alter table public.curriculum_homework_solutions enable row level security;

create policy homework_sets_read on public.curriculum_homework_sets for select to authenticated
using (private.is_management() or private.current_role()='tutor' or (status='published' and exists (
  select 1 from public.assignments a where a.curriculum_homework_set_id=id and private.can_access_student(a.student_id)
)));
create policy homework_sets_management_insert on public.curriculum_homework_sets for insert to authenticated with check (private.is_management());
create policy homework_sets_management_update on public.curriculum_homework_sets for update to authenticated using (private.is_management()) with check (private.is_management());
create policy homework_sets_management_delete on public.curriculum_homework_sets for delete to authenticated using (private.is_management());

create policy homework_items_read on public.curriculum_homework_items for select to authenticated
using (private.is_management() or private.current_role()='tutor' or exists (
  select 1 from public.curriculum_homework_sets h join public.assignments a on a.curriculum_homework_set_id=h.id
  where h.id=homework_set_id and h.status='published' and private.can_access_student(a.student_id)
    and (a.homework_difficulty_band='mixed' or a.homework_difficulty_band=difficulty_band)
));
create policy homework_items_management_insert on public.curriculum_homework_items for insert to authenticated with check (private.is_management());
create policy homework_items_management_update on public.curriculum_homework_items for update to authenticated using (private.is_management()) with check (private.is_management());
create policy homework_items_management_delete on public.curriculum_homework_items for delete to authenticated using (private.is_management());

create policy homework_solutions_staff_read on public.curriculum_homework_solutions for select to authenticated
using (private.is_management() or private.current_role()='tutor' or exists (
  select 1 from public.curriculum_homework_items i
  join public.curriculum_homework_sets h on h.id=i.homework_set_id
  join public.assignments a on a.curriculum_homework_set_id=h.id
  join public.assignment_submissions s on s.assignment_id=a.id and s.student_id=a.student_id
  where i.id=item_id and h.status='published' and private.can_access_student(a.student_id)
    and (a.homework_difficulty_band='mixed' or a.homework_difficulty_band=i.difficulty_band)
));
create policy homework_solutions_management_insert on public.curriculum_homework_solutions for insert to authenticated with check (private.is_management());
create policy homework_solutions_management_update on public.curriculum_homework_solutions for update to authenticated using (private.is_management()) with check (private.is_management());
create policy homework_solutions_management_delete on public.curriculum_homework_solutions for delete to authenticated using (private.is_management());

grant select,insert,update,delete on public.curriculum_homework_sets,public.curriculum_homework_items,public.curriculum_homework_solutions to authenticated;
revoke all on public.curriculum_homework_sets,public.curriculum_homework_items,public.curriculum_homework_solutions from anon;

create or replace function private.guard_curriculum_lesson_publication()
returns trigger language plpgsql set search_path=''
as $function$
declare set_id uuid;
begin
  if new.status='published' and old.status is distinct from new.status and new.homework_required then
    select h.id into set_id from public.curriculum_homework_sets h where h.lesson_id=new.id and h.status='published';
    if set_id is null then raise exception 'A lesson cannot be published until its required homework set is published.'; end if;
    if not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=set_id and i.difficulty_band='foundation')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=set_id and i.difficulty_band='grade_level')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=set_id and i.difficulty_band='advanced') then
      raise exception 'Published homework must include Foundation, Grade-level and Advanced tasks.';
    end if;
  end if;
  return new;
end
$function$;
create trigger curriculum_lesson_homework_publish_guard before update of status on public.curriculum_lessons
for each row execute function private.guard_curriculum_lesson_publication();

create or replace function private.guard_curriculum_homework_publication()
returns trigger language plpgsql set search_path=''
as $function$
begin
  if new.status='published' and old.status is distinct from new.status then
    if not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='foundation')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='grade_level')
       or not exists(select 1 from public.curriculum_homework_items i where i.homework_set_id=new.id and i.difficulty_band='advanced') then
      raise exception 'Homework needs at least one task at each of the three difficulty levels before publication.';
    end if;
    if not exists(select 1 from public.curriculum_homework_solutions s join public.curriculum_homework_items i on i.id=s.item_id where i.homework_set_id=new.id) then
      raise exception 'Homework needs worked solutions before publication.';
    end if;
  end if;
  return new;
end
$function$;
create trigger curriculum_homework_publish_guard before update of status on public.curriculum_homework_sets
for each row execute function private.guard_curriculum_homework_publication();