create table public.curricula (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  title text not null,
  board text not null,
  country_code text,
  grade_band text,
  grade_levels text[] not null default '{}',
  programme_type text not null default 'school' check (programme_type in ('school','enrichment','test_prep')),
  description text,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  version integer not null default 1 check (version > 0),
  effective_from date,
  owner_id uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_standards (
  id uuid primary key default gen_random_uuid(),
  curriculum_id uuid not null references public.curricula(id) on delete cascade,
  framework text not null,
  standard_code text not null,
  title text not null,
  description text,
  grade_level text,
  subject_id text references public.subjects(id) on delete set null,
  created_at timestamptz not null default now(),
  unique (curriculum_id, framework, standard_code)
);
create table public.curriculum_units (
  id uuid primary key default gen_random_uuid(),
  curriculum_id uuid not null references public.curricula(id) on delete cascade,
  subject_id text not null references public.subjects(id),
  grade_level text not null,
  term text,
  title text not null,
  description text,
  learning_outcomes text[] not null default '{}',
  sequence_no integer not null default 1 check (sequence_no > 0),
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_topics (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.curriculum_units(id) on delete cascade,
  title text not null,
  description text,
  sequence_no integer not null default 1 check (sequence_no > 0),
  estimated_minutes integer not null default 60 check (estimated_minutes between 5 and 600),
  learning_objectives text[] not null default '{}',
  key_vocabulary text[] not null default '{}',
  prerequisites text[] not null default '{}',
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_topic_standards (
  topic_id uuid not null references public.curriculum_topics(id) on delete cascade,
  standard_id uuid not null references public.curriculum_standards(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (topic_id, standard_id)
);
create table public.curriculum_lessons (
  id uuid primary key default gen_random_uuid(),
  topic_id uuid not null references public.curriculum_topics(id) on delete cascade,
  title text not null,
  lesson_duration_minutes integer not null default 60 check (lesson_duration_minutes between 20 and 180),
  lesson_type text not null default 'core' check (lesson_type in ('core','enrichment','revision','assessment')),
  learning_objectives text[] not null default '{}',
  teaching_approach text not null default 'Concept-based, interactive and application-oriented',
  lesson_segments jsonb not null default '[]'::jsonb check (jsonb_typeof(lesson_segments) = 'array'),
  materials text[] not null default '{}',
  teacher_notes text,
  student_summary text,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_assessments (
  id uuid primary key default gen_random_uuid(),
  topic_id uuid not null references public.curriculum_topics(id) on delete cascade,
  title text not null,
  assessment_type text not null default 'practice' check (assessment_type in ('diagnostic','practice','formative','summative','project')),
  difficulty text not null default 'mixed' check (difficulty in ('foundation','standard','advanced','mixed')),
  duration_minutes integer check (duration_minutes between 1 and 600),
  max_score numeric(8,2) not null default 0 check (max_score >= 0),
  instructions text,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table public.curriculum_questions (
  id uuid primary key default gen_random_uuid(),
  assessment_id uuid not null references public.curriculum_assessments(id) on delete cascade,
  question_no integer not null check (question_no > 0),
  question_type text not null check (question_type in ('multiple_choice','multi_select','short_answer','extended_response','true_false','numeric')),
  prompt jsonb not null,
  options jsonb not null default '[]'::jsonb check (jsonb_typeof(options) = 'array'),
  correct_answer jsonb,
  explanation text,
  marks numeric(8,2) not null default 1 check (marks >= 0),
  sequence_no integer not null default 1 check (sequence_no > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (assessment_id, question_no)
);
create table public.curriculum_documents (
  id uuid primary key default gen_random_uuid(),
  curriculum_id uuid not null references public.curricula(id) on delete cascade,
  unit_id uuid references public.curriculum_units(id) on delete cascade,
  topic_id uuid references public.curriculum_topics(id) on delete cascade,
  lesson_id uuid references public.curriculum_lessons(id) on delete cascade,
  title text not null,
  document_type text not null default 'resource' check (document_type in ('curriculum_pdf','lesson_plan','worksheet','answer_key','reading','slides','other')),
  source_type text not null check (source_type in ('generated','uploaded')),
  storage_bucket text not null default 'learnify-curriculum',
  storage_path text not null unique,
  mime_type text not null default 'application/pdf',
  file_size_bytes bigint check (file_size_bytes is null or file_size_bytes >= 0),
  document_version integer not null default 1 check (document_version > 0),
  generated_payload jsonb,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  visible_to_learners boolean not null default false,
  uploaded_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (num_nonnulls(unit_id, topic_id, lesson_id) <= 1)
);
create index curricula_status_idx on public.curricula(status, programme_type);
create index curriculum_standards_curriculum_idx on public.curriculum_standards(curriculum_id, framework);
create index curriculum_units_curriculum_idx on public.curriculum_units(curriculum_id, sequence_no);
create index curriculum_units_subject_grade_idx on public.curriculum_units(subject_id, grade_level);
create index curriculum_topics_unit_idx on public.curriculum_topics(unit_id, sequence_no);
create index curriculum_lessons_topic_idx on public.curriculum_lessons(topic_id, status);
create index curriculum_assessments_topic_idx on public.curriculum_assessments(topic_id, status);
create index curriculum_questions_assessment_idx on public.curriculum_questions(assessment_id, sequence_no);
create index curriculum_documents_curriculum_idx on public.curriculum_documents(curriculum_id, status);
create index curriculum_documents_topic_idx on public.curriculum_documents(topic_id);
alter table public.curricula enable row level security;
alter table public.curriculum_standards enable row level security;
alter table public.curriculum_units enable row level security;
alter table public.curriculum_topics enable row level security;
alter table public.curriculum_topic_standards enable row level security;
alter table public.curriculum_lessons enable row level security;
alter table public.curriculum_assessments enable row level security;
alter table public.curriculum_questions enable row level security;
alter table public.curriculum_documents enable row level security;
create policy curricula_read_published_or_staff on public.curricula for select to authenticated using (status = 'published' or private.is_staff() or private.current_role() = 'tutor');
create policy curricula_management_insert on public.curricula for insert to authenticated with check (private.is_management());
create policy curricula_management_update on public.curricula for update to authenticated using (private.is_management()) with check (private.is_management());
create policy curricula_management_delete on public.curricula for delete to authenticated using (private.is_management());
create policy curriculum_standards_read on public.curriculum_standards for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or exists (select 1 from public.curricula c where c.id = curriculum_id and c.status = 'published'));
create policy curriculum_standards_management_all on public.curriculum_standards for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_units_read on public.curriculum_units for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or exists (select 1 from public.curricula c where c.id = curriculum_id and c.status = 'published'));
create policy curriculum_units_management_all on public.curriculum_units for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_topics_read on public.curriculum_topics for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or exists (select 1 from public.curriculum_units u join public.curricula c on c.id = u.curriculum_id where u.id = unit_id and c.status = 'published'));
create policy curriculum_topics_management_all on public.curriculum_topics for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_topic_standards_read on public.curriculum_topic_standards for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or exists (select 1 from public.curriculum_topics t join public.curriculum_units u on u.id = t.unit_id join public.curricula c on c.id = u.curriculum_id where t.id = topic_id and c.status = 'published'));
create policy curriculum_topic_standards_management_all on public.curriculum_topic_standards for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_lessons_read on public.curriculum_lessons for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or exists (select 1 from public.curriculum_topics t join public.curriculum_units u on u.id = t.unit_id join public.curricula c on c.id = u.curriculum_id where t.id = topic_id and c.status = 'published'));
create policy curriculum_lessons_management_all on public.curriculum_lessons for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_assessments_read on public.curriculum_assessments for select to authenticated using ((status = 'published' and exists (select 1 from public.curriculum_topics t join public.curriculum_units u on u.id = t.unit_id join public.curricula c on c.id = u.curriculum_id where t.id = topic_id and c.status = 'published')) or private.is_staff() or private.current_role() = 'tutor');
create policy curriculum_assessments_management_all on public.curriculum_assessments for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_questions_staff_read on public.curriculum_questions for select to authenticated using (private.is_staff() or private.current_role() = 'tutor');
create policy curriculum_questions_management_all on public.curriculum_questions for all to authenticated using (private.is_management()) with check (private.is_management());
create policy curriculum_documents_read on public.curriculum_documents for select to authenticated using (private.is_staff() or private.current_role() = 'tutor' or (status = 'published' and visible_to_learners and exists (select 1 from public.curricula c where c.id = curriculum_id and c.status = 'published')));
create policy curriculum_documents_management_all on public.curriculum_documents for all to authenticated using (private.is_management()) with check (private.is_management());
grant select, insert, update, delete on public.curricula, public.curriculum_standards, public.curriculum_units, public.curriculum_topics, public.curriculum_topic_standards, public.curriculum_lessons, public.curriculum_assessments, public.curriculum_questions, public.curriculum_documents to authenticated;
revoke all on public.curricula, public.curriculum_standards, public.curriculum_units, public.curriculum_topics, public.curriculum_topic_standards, public.curriculum_lessons, public.curriculum_assessments, public.curriculum_questions, public.curriculum_documents from anon;
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('learnify-curriculum', 'learnify-curriculum', false, 20971520, array['application/pdf','image/png','image/jpeg'])
on conflict (id) do update set public=false, file_size_limit=excluded.file_size_limit, allowed_mime_types=excluded.allowed_mime_types;
create policy learnify_curriculum_storage_read on storage.objects for select to authenticated using (bucket_id='learnify-curriculum' and (private.is_management() or private.is_staff() or private.current_role()='tutor' or exists (select 1 from public.curriculum_documents d join public.curricula c on c.id=d.curriculum_id where d.storage_bucket='learnify-curriculum' and d.storage_path=storage.objects.name and d.status='published' and d.visible_to_learners=true and c.status='published')));
create policy learnify_curriculum_storage_insert on storage.objects for insert to authenticated with check (bucket_id='learnify-curriculum' and private.is_management());
create policy learnify_curriculum_storage_update on storage.objects for update to authenticated using (bucket_id='learnify-curriculum' and private.is_management()) with check (bucket_id='learnify-curriculum' and private.is_management());
create policy learnify_curriculum_storage_delete on storage.objects for delete to authenticated using (bucket_id='learnify-curriculum' and private.is_management());