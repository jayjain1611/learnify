-- Keep answer keys and explanations out of student-readable question rows.
alter table public.questions drop column if exists answer_key;
alter table public.questions drop column if exists explanation;

create table if not exists public.question_answer_keys (
  question_id uuid primary key references public.questions(id) on delete cascade,
  answer_key jsonb not null,
  explanation text,
  updated_at timestamptz not null default now()
);
alter table public.question_answer_keys enable row level security;

drop policy if exists "question access" on public.questions;
create policy "question access" on public.questions
for select to authenticated using (
  public.has_role('admin') or public.has_role('teacher')
  or (status = 'published' and lesson_id is not null and public.can_access_lesson(lesson_id))
);
drop policy if exists "admins manage questions" on public.questions;
create policy "admins manage questions" on public.questions
for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "teachers read answer keys" on public.question_answer_keys;
create policy "teachers read answer keys" on public.question_answer_keys
for select to authenticated using (public.has_role('admin') or public.has_role('teacher'));
drop policy if exists "admins manage answer keys" on public.question_answer_keys;
create policy "admins manage answer keys" on public.question_answer_keys
for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

drop policy if exists "assessment access" on public.assessments;
create policy "assessment access" on public.assessments
for select to authenticated using (
  public.has_role('admin') or public.has_role('teacher')
  or (status = 'published' and public.can_access_unit(unit_id))
);
drop policy if exists "assessment item access" on public.assessment_items;
create policy "assessment item access" on public.assessment_items
for select to authenticated using (
  exists (select 1 from public.assessments a where a.id = assessment_id and
    (public.has_role('admin') or public.has_role('teacher') or (a.status = 'published' and public.can_access_unit(a.unit_id))))
);

drop policy if exists "document access" on public.curriculum_documents;
create policy "document access" on public.curriculum_documents
for select to authenticated using (
  public.has_role('admin') or public.has_role('teacher')
  or (document_kind <> 'answer_key' and (
    (lesson_id is not null and public.can_access_lesson(lesson_id))
    or (unit_id is not null and public.can_access_unit(unit_id))
    or (assessment_id is not null and exists (select 1 from public.assessments a where a.id = assessment_id and public.can_access_unit(a.unit_id)))
  ))
);

drop policy if exists "curriculum files readable by authorised users" on storage.objects;
create policy "curriculum files readable by authorised users" on storage.objects
for select to authenticated using (
  bucket_id = 'curriculum-documents' and (
    public.has_role('admin') or public.has_role('teacher')
    or exists (
      select 1 from public.curriculum_documents d
      where d.storage_path = name and d.document_kind <> 'answer_key'
        and ((d.lesson_id is not null and public.can_access_lesson(d.lesson_id))
          or (d.unit_id is not null and public.can_access_unit(d.unit_id))
          or (d.assessment_id is not null and exists (select 1 from public.assessments a where a.id = d.assessment_id and public.can_access_unit(a.unit_id))))
    )
  )
);

drop policy if exists "students create own attempts" on public.assessment_attempts;
create policy "students create own attempts" on public.assessment_attempts
for insert to authenticated with check (
  student_id = auth.uid() and exists (
    select 1 from public.assessments a
    where a.id = assessment_id and a.status = 'published' and public.can_access_unit(a.unit_id)
  )
);
drop policy if exists "students update own attempts" on public.assessment_attempts;
create policy "students update own attempts" on public.assessment_attempts
for update to authenticated using (student_id = auth.uid()) with check (student_id = auth.uid());
