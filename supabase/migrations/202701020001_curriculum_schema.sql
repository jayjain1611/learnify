-- Learnify Curriculum Studio
-- Apply in Supabase SQL Editor. Safe to re-run where CREATE IF NOT EXISTS is used.
create extension if not exists pgcrypto;

do $ begin create type public.app_role as enum ('admin', 'teacher', 'student', 'parent'); exception when duplicate_object then null; end $;
do $ begin create type public.content_status as enum ('draft', 'review', 'published', 'archived'); exception when duplicate_object then null; end $;
do $ begin create type public.document_kind as enum ('lesson_plan', 'worksheet', 'answer_key', 'assessment', 'resource'); exception when duplicate_object then null; end $;
do $ begin create type public.document_source as enum ('generated', 'manual_upload'); exception when duplicate_object then null; end $;

create table if not exists public.user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.app_role not null,
  created_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table if not exists public.parent_student_links (
  parent_id uuid not null references auth.users(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (parent_id, student_id),
  check (parent_id <> student_id)
);

create table if not exists public.teacher_student_assignments (
  teacher_id uuid not null references auth.users(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (teacher_id, student_id),
  check (teacher_id <> student_id)
);

create table if not exists public.curriculum_versions (
  id uuid primary key default gen_random_uuid(),
  subject text not null,
  grade_level smallint not null check (grade_level between 1 and 12),
  title text not null,
  description text,
  pathway text not null default 'standard',
  academic_year text,
  version_number integer not null default 1 check (version_number > 0),
  status public.content_status not null default 'draft',
  created_by uuid references auth.users(id) on delete set null,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (subject, grade_level, pathway, academic_year, version_number)
);

create table if not exists public.standards (
  id uuid primary key default gen_random_uuid(),
  framework text not null default 'CCSS-M',
  code text not null,
  domain text,
  description text not null,
  source_url text,
  created_at timestamptz not null default now(),
  unique (framework, code)
);

create table if not exists public.units (
  id uuid primary key default gen_random_uuid(),
  curriculum_version_id uuid not null references public.curriculum_versions(id) on delete cascade,
  unit_number integer not null check (unit_number > 0),
  title text not null,
  description text,
  duration_weeks numeric(4,1) check (duration_weeks is null or duration_weeks > 0),
  sort_order integer not null default 0,
  status public.content_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (curriculum_version_id, unit_number)
);

create table if not exists public.learning_objectives (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.units(id) on delete cascade,
  standard_id uuid references public.standards(id) on delete set null,
  code text,
  title text not null,
  description text,
  success_criteria jsonb not null default '[]'::jsonb,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.lessons (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.units(id) on delete cascade,
  lesson_number integer not null check (lesson_number > 0),
  title text not null,
  duration_minutes integer not null default 60 check (duration_minutes between 10 and 180),
  overview text,
  learning_objectives jsonb not null default '[]'::jsonb,
  lesson_content jsonb not null default '{}'::jsonb,
  teacher_notes text,
  difficulty text not null default 'core' check (difficulty in ('foundation', 'core', 'enrichment')),
  status public.content_status not null default 'draft',
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (unit_id, lesson_number)
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  lesson_id uuid references public.lessons(id) on delete cascade,
  standard_id uuid references public.standards(id) on delete set null,
  question_type text not null default 'short_answer',
  difficulty text not null default 'core' check (difficulty in ('foundation', 'core', 'enrichment')),
  prompt jsonb not null,
  answer_key jsonb,
  explanation text,
  points numeric(6,2) not null default 1 check (points >= 0),
  status public.content_status not null default 'draft',
  created_at timestamptz not null default now()
);

create table if not exists public.assessments (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.units(id) on delete cascade,
  title text not null,
  assessment_type text not null default 'unit_test',
  instructions text,
  time_limit_minutes integer,
  total_points numeric(7,2) not null default 0,
  settings jsonb not null default '{}'::jsonb,
  status public.content_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.assessment_items (
  assessment_id uuid not null references public.assessments(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  points numeric(6,2) not null default 1 check (points >= 0),
  sort_order integer not null default 0,
  primary key (assessment_id, question_id)
);

create table if not exists public.curriculum_documents (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid references public.units(id) on delete cascade,
  lesson_id uuid references public.lessons(id) on delete cascade,
  assessment_id uuid references public.assessments(id) on delete cascade,
  title text not null,
  document_kind public.document_kind not null default 'resource',
  source public.document_source not null default 'manual_upload',
  storage_path text not null,
  mime_type text not null default 'application/pdf',
  file_size_bytes bigint,
  uploaded_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  check (num_nonnulls(unit_id, lesson_id, assessment_id) = 1)
);

create table if not exists public.enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references auth.users(id) on delete cascade,
  curriculum_version_id uuid not null references public.curriculum_versions(id) on delete restrict,
  status text not null default 'active' check (status in ('active', 'paused', 'completed', 'withdrawn')),
  enrolled_by uuid references auth.users(id) on delete set null,
  enrolled_at timestamptz not null default now(),
  unique (student_id, curriculum_version_id)
);

create table if not exists public.lesson_progress (
  id uuid primary key default gen_random_uuid(),
  enrollment_id uuid not null references public.enrollments(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  status text not null default 'not_started' check (status in ('not_started', 'in_progress', 'completed', 'needs_review')),
  mastery_level text check (mastery_level is null or mastery_level in ('beginning', 'developing', 'proficient', 'advanced')),
  score numeric(6,2),
  teacher_feedback text,
  updated_by uuid references auth.users(id) on delete set null,
  completed_at timestamptz,
  updated_at timestamptz not null default now(),
  unique (enrollment_id, lesson_id)
);

create table if not exists public.assessment_attempts (
  id uuid primary key default gen_random_uuid(),
  assessment_id uuid not null references public.assessments(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  responses jsonb not null default '{}'::jsonb,
  score numeric(7,2),
  max_score numeric(7,2),
  submitted_at timestamptz,
  created_at timestamptz not null default now()
);

create index if not exists idx_curriculum_grade_subject on public.curriculum_versions(subject, grade_level, status);
create index if not exists idx_units_curriculum_sort on public.units(curriculum_version_id, sort_order);
create index if not exists idx_lessons_unit_sort on public.lessons(unit_id, sort_order);
create index if not exists idx_documents_lesson on public.curriculum_documents(lesson_id);
create index if not exists idx_enrollments_student on public.enrollments(student_id);
create index if not exists idx_progress_enrollment on public.lesson_progress(enrollment_id);

create or replace function public.has_role(target_role public.app_role)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.user_roles where user_id = auth.uid() and role = target_role); $$;

create or replace function public.can_access_curriculum(target_curriculum uuid)
returns boolean language sql stable security definer set search_path = public
as $$
  select
    public.has_role('admin') or public.has_role('teacher')
    or exists (
      select 1 from public.enrollments e
      where e.curriculum_version_id = target_curriculum
        and (e.student_id = auth.uid()
          or exists (select 1 from public.parent_student_links p where p.parent_id = auth.uid() and p.student_id = e.student_id)
          or exists (select 1 from public.teacher_student_assignments t where t.teacher_id = auth.uid() and t.student_id = e.student_id))
    );
$$;

create or replace function public.can_access_unit(target_unit uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.units u where u.id = target_unit and public.can_access_curriculum(u.curriculum_version_id)); $$;

create or replace function public.can_access_lesson(target_lesson uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.lessons l join public.units u on u.id = l.unit_id where l.id = target_lesson and public.can_access_curriculum(u.curriculum_version_id)); $$;

create or replace function public.can_access_enrollment(target_enrollment uuid)
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.enrollments e where e.id = target_enrollment and (e.student_id = auth.uid() or public.has_role('admin') or exists (select 1 from public.parent_student_links p where p.parent_id = auth.uid() and p.student_id = e.student_id) or exists (select 1 from public.teacher_student_assignments t where t.teacher_id = auth.uid() and t.student_id = e.student_id))); $$;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$ begin new.updated_at = now(); return new; end; $$;

drop trigger if exists trg_curriculum_updated_at on public.curriculum_versions;
create trigger trg_curriculum_updated_at before update on public.curriculum_versions for each row execute function public.set_updated_at();
drop trigger if exists trg_units_updated_at on public.units;
create trigger trg_units_updated_at before update on public.units for each row execute function public.set_updated_at();
drop trigger if exists trg_lessons_updated_at on public.lessons;
create trigger trg_lessons_updated_at before update on public.lessons for each row execute function public.set_updated_at();
drop trigger if exists trg_assessments_updated_at on public.assessments;
create trigger trg_assessments_updated_at before update on public.assessments for each row execute function public.set_updated_at();

alter table public.user_roles enable row level security;
alter table public.parent_student_links enable row level security;
alter table public.teacher_student_assignments enable row level security;
alter table public.curriculum_versions enable row level security;
alter table public.standards enable row level security;
alter table public.units enable row level security;
alter table public.learning_objectives enable row level security;
alter table public.lessons enable row level security;
alter table public.questions enable row level security;
alter table public.assessments enable row level security;
alter table public.assessment_items enable row level security;
alter table public.curriculum_documents enable row level security;
alter table public.enrollments enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.assessment_attempts enable row level security;

drop policy if exists "users read own roles" on public.user_roles;
create policy "users read own roles" on public.user_roles for select to authenticated using (user_id = auth.uid() or public.has_role('admin'));
drop policy if exists "admins manage roles" on public.user_roles;
create policy "admins manage roles" on public.user_roles for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "linked users read relationships" on public.parent_student_links;
create policy "linked users read relationships" on public.parent_student_links for select to authenticated using (parent_id = auth.uid() or student_id = auth.uid() or public.has_role('admin'));
drop policy if exists "admins manage parent links" on public.parent_student_links;
create policy "admins manage parent links" on public.parent_student_links for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "teachers read own assignments" on public.teacher_student_assignments;
create policy "teachers read own assignments" on public.teacher_student_assignments for select to authenticated using (teacher_id = auth.uid() or public.has_role('admin'));
drop policy if exists "admins manage teacher assignments" on public.teacher_student_assignments;
create policy "admins manage teacher assignments" on public.teacher_student_assignments for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "curriculum access" on public.curriculum_versions;
create policy "curriculum access" on public.curriculum_versions for select to authenticated using (status = 'published' or public.can_access_curriculum(id) or public.has_role('admin'));
drop policy if exists "admins manage curriculum" on public.curriculum_versions;
create policy "admins manage curriculum" on public.curriculum_versions for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "authenticated read standards" on public.standards;
create policy "authenticated read standards" on public.standards for select to authenticated using (true);
drop policy if exists "admins manage standards" on public.standards;
create policy "admins manage standards" on public.standards for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "unit access" on public.units;
create policy "unit access" on public.units for select to authenticated using (public.can_access_curriculum(curriculum_version_id) or (status = 'published' and exists (select 1 from public.curriculum_versions c where c.id = curriculum_version_id and c.status = 'published')));
drop policy if exists "admins manage units" on public.units;
create policy "admins manage units" on public.units for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "objective access" on public.learning_objectives;
create policy "objective access" on public.learning_objectives for select to authenticated using (public.can_access_unit(unit_id));
drop policy if exists "admins manage objectives" on public.learning_objectives;
create policy "admins manage objectives" on public.learning_objectives for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "lesson access" on public.lessons;
create policy "lesson access" on public.lessons for select to authenticated using (public.can_access_unit(unit_id) or (status = 'published' and exists (select 1 from public.units u join public.curriculum_versions c on c.id = u.curriculum_version_id where u.id = unit_id and u.status = 'published' and c.status = 'published')));
drop policy if exists "admins manage lessons" on public.lessons;
create policy "admins manage lessons" on public.lessons for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "question access" on public.questions;
create policy "question access" on public.questions for select to authenticated using (public.has_role('admin') or (lesson_id is not null and public.can_access_lesson(lesson_id)));
drop policy if exists "admins manage questions" on public.questions;
create policy "admins manage questions" on public.questions for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "assessment access" on public.assessments;
create policy "assessment access" on public.assessments for select to authenticated using (public.can_access_unit(unit_id));
drop policy if exists "admins manage assessments" on public.assessments;
create policy "admins manage assessments" on public.assessments for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "assessment item access" on public.assessment_items;
create policy "assessment item access" on public.assessment_items for select to authenticated using (exists (select 1 from public.assessments a where a.id = assessment_id and public.can_access_unit(a.unit_id)));
drop policy if exists "admins manage assessment items" on public.assessment_items;
create policy "admins manage assessment items" on public.assessment_items for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "document access" on public.curriculum_documents;
create policy "document access" on public.curriculum_documents for select to authenticated using (public.has_role('admin') or (lesson_id is not null and public.can_access_lesson(lesson_id)) or (unit_id is not null and public.can_access_unit(unit_id)) or (assessment_id is not null and exists (select 1 from public.assessments a where a.id = assessment_id and public.can_access_unit(a.unit_id))));
drop policy if exists "admins manage documents" on public.curriculum_documents;
create policy "admins manage documents" on public.curriculum_documents for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "enrollment access" on public.enrollments;
create policy "enrollment access" on public.enrollments for select to authenticated using (student_id = auth.uid() or public.has_role('admin') or exists (select 1 from public.parent_student_links p where p.parent_id = auth.uid() and p.student_id = enrollments.student_id) or exists (select 1 from public.teacher_student_assignments t where t.teacher_id = auth.uid() and t.student_id = enrollments.student_id));
drop policy if exists "admins manage enrollments" on public.enrollments;
create policy "admins manage enrollments" on public.enrollments for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "progress access" on public.lesson_progress;
create policy "progress access" on public.lesson_progress for select to authenticated using (public.can_access_enrollment(enrollment_id));
drop policy if exists "student or teacher update progress" on public.lesson_progress;
create policy "student or teacher update progress" on public.lesson_progress for insert to authenticated with check (public.can_access_enrollment(enrollment_id) and (public.has_role('admin') or public.has_role('teacher') or exists (select 1 from public.enrollments e where e.id = enrollment_id and e.student_id = auth.uid())));
create policy "student or teacher edit progress" on public.lesson_progress for update to authenticated using (public.can_access_enrollment(enrollment_id) and (public.has_role('admin') or public.has_role('teacher') or exists (select 1 from public.enrollments e where e.id = enrollment_id and e.student_id = auth.uid()))) with check (public.can_access_enrollment(enrollment_id));

drop policy if exists "assessment attempt access" on public.assessment_attempts;
create policy "assessment attempt access" on public.assessment_attempts for select to authenticated using (student_id = auth.uid() or public.has_role('admin') or exists (select 1 from public.teacher_student_assignments t where t.teacher_id = auth.uid() and t.student_id = assessment_attempts.student_id) or exists (select 1 from public.parent_student_links p where p.parent_id = auth.uid() and p.student_id = assessment_attempts.student_id));
create policy "students create own attempts" on public.assessment_attempts for insert to authenticated with check (student_id = auth.uid());
create policy "students update own attempts" on public.assessment_attempts for update to authenticated using (student_id = auth.uid()) with check (student_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('curriculum-documents', 'curriculum-documents', false, 20971520, array['application/pdf','image/png','image/jpeg','image/webp','video/mp4'])
on conflict (id) do nothing;

drop policy if exists "curriculum files readable by authorised users" on storage.objects;
create policy "curriculum files readable by authorised users" on storage.objects for select to authenticated using (bucket_id = 'curriculum-documents' and (public.has_role('admin') or exists (select 1 from public.curriculum_documents d where d.storage_path = name and ((d.lesson_id is not null and public.can_access_lesson(d.lesson_id)) or (d.unit_id is not null and public.can_access_unit(d.unit_id)) or (d.assessment_id is not null and exists (select 1 from public.assessments a where a.id = d.assessment_id and public.can_access_unit(a.unit_id))))));
drop policy if exists "admins upload curriculum files" on storage.objects;
create policy "admins upload curriculum files" on storage.objects for insert to authenticated with check (bucket_id = 'curriculum-documents' and public.has_role('admin'));
drop policy if exists "admins update curriculum files" on storage.objects;
create policy "admins update curriculum files" on storage.objects for update to authenticated using (bucket_id = 'curriculum-documents' and public.has_role('admin')) with check (bucket_id = 'curriculum-documents' and public.has_role('admin'));
drop policy if exists "admins delete curriculum files" on storage.objects;
create policy "admins delete curriculum files" on storage.objects for delete to authenticated using (bucket_id = 'curriculum-documents' and public.has_role('admin'));

-- Seed the Grade 1 Common Core standards used by the initial mathematics curriculum.
insert into public.standards (framework, code, domain, description, source_url) values
('CCSS-M','1.OA.1','Operations and Algebraic Thinking','Use addition and subtraction within 20 to solve word problems involving situations of adding to, taking from, putting together, taking apart, and comparing, with unknowns in all positions.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.2','Operations and Algebraic Thinking','Solve word problems that call for addition of three whole numbers whose sum is less than or equal to 20.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.3','Operations and Algebraic Thinking','Apply properties of operations as strategies to add and subtract.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.4','Operations and Algebraic Thinking','Understand subtraction as an unknown-addend problem.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.5','Operations and Algebraic Thinking','Relate counting to addition and subtraction.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.6','Operations and Algebraic Thinking','Add and subtract within 20, demonstrating fluency for addition and subtraction within 10.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.7','Operations and Algebraic Thinking','Understand the meaning of the equal sign, and determine if equations involving addition and subtraction are true or false.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.OA.8','Operations and Algebraic Thinking','Determine the unknown whole number in an addition or subtraction equation relating three whole numbers.','https://www.thecorestandards.org/Math/Content/1/OA/'),
('CCSS-M','1.NBT.1','Number and Operations in Base Ten','Count to 120, starting at any number less than 120; read and write numerals and represent a number of objects with a written numeral.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.NBT.2','Number and Operations in Base Ten','Understand that the two digits of a two-digit number represent amounts of tens and ones.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.NBT.3','Number and Operations in Base Ten','Compare two two-digit numbers based on meanings of the tens and ones digits.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.NBT.4','Number and Operations in Base Ten','Add within 100, including adding a two-digit number and a one-digit number, and adding a two-digit number and a multiple of 10.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.NBT.5','Number and Operations in Base Ten','Given a two-digit number, mentally find 10 more or 10 less than the number.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.NBT.6','Number and Operations in Base Ten','Subtract multiples of 10 in the range 10–90 from multiples of 10 in the range 10–90.','https://www.thecorestandards.org/Math/Content/1/NBT/'),
('CCSS-M','1.MD.1','Measurement and Data','Order three objects by length; compare the lengths of two objects indirectly by using a third object.','https://www.thecorestandards.org/Math/Content/1/MD/'),
('CCSS-M','1.MD.2','Measurement and Data','Express the length of an object as a whole number of length units.','https://www.thecorestandards.org/Math/Content/1/MD/'),
('CCSS-M','1.MD.3','Measurement and Data','Tell and write time in hours and half-hours using analog and digital clocks.','https://www.thecorestandards.org/Math/Content/1/MD/'),
('CCSS-M','1.MD.4','Measurement and Data','Organize, represent, and interpret data with up to three categories.','https://www.thecorestandards.org/Math/Content/1/MD/'),
('CCSS-M','1.G.1','Geometry','Distinguish between defining attributes and non-defining attributes; build and draw shapes to possess defining attributes.','https://www.thecorestandards.org/Math/Content/1/G/'),
('CCSS-M','1.G.2','Geometry','Compose two-dimensional shapes or three-dimensional shapes to create a composite shape.','https://www.thecorestandards.org/Math/Content/1/G/'),
('CCSS-M','1.G.3','Geometry','Partition circles and rectangles into two and four equal shares and describe the shares using halves and fourths.','https://www.thecorestandards.org/Math/Content/1/G/')
on conflict (framework, code) do update set domain = excluded.domain, description = excluded.description, source_url = excluded.source_url;
