create table public.curriculum_policy_settings (
  id text primary key default 'default' check (id = 'default'),
  programme_types text[] not null default array['school','enrichment']::text[],
  standard_lesson_duration_minutes integer not null default 60 check (standard_lesson_duration_minutes between 20 and 180),
  teaching_approach text not null default 'Concept-based, interactive and application-oriented',
  high_school_pathway_mode text not null default 'both' check (high_school_pathway_mode in ('both','school_only','enrichment_only')),
  high_school_pathway_options text[] not null default '{}',
  policy_notes text,
  updated_by uuid references public.profiles(id) on delete set null,
  updated_at timestamptz not null default now()
);
alter table public.curriculum_policy_settings enable row level security;
create policy curriculum_policy_read on public.curriculum_policy_settings for select to authenticated using (private.is_management() or private.current_role()='tutor');
create policy curriculum_policy_insert on public.curriculum_policy_settings for insert to authenticated with check (private.is_management());
create policy curriculum_policy_update on public.curriculum_policy_settings for update to authenticated using (private.is_management()) with check (private.is_management());
grant select, insert, update on public.curriculum_policy_settings to authenticated;
revoke all on public.curriculum_policy_settings from anon;
insert into public.curriculum_policy_settings (id,programme_types,standard_lesson_duration_minutes,teaching_approach,high_school_pathway_mode,policy_notes)
values ('default',array['school','enrichment']::text[],60,'Concept-based, interactive and application-oriented','both','Initial Learnify academic policy confirmed by the owner.')
on conflict (id) do update set programme_types=excluded.programme_types,standard_lesson_duration_minutes=excluded.standard_lesson_duration_minutes,teaching_approach=excluded.teaching_approach,high_school_pathway_mode=excluded.high_school_pathway_mode,policy_notes=excluded.policy_notes,updated_at=now();