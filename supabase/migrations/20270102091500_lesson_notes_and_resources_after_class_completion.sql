-- Progressive lesson-content release policy for Learnify.
-- Course outline (published units/topics) may be visible from enrolment.
-- Detailed lesson records, class notes and lesson-linked files unlock after a completed booking.

alter table public.curriculum_policy_settings
  add column if not exists lesson_notes_release_policy text not null default 'after_class_completed'
  check (lesson_notes_release_policy in ('immediate','after_class_completed'));

update public.curriculum_policy_settings
set lesson_notes_release_policy='after_class_completed',
    policy_notes=coalesce(policy_notes,'') || ' Learner-facing lesson notes and lesson-specific resources unlock only after the linked class booking is marked completed.',
    updated_at=now()
where id='default';

alter table public.class_bookings
  add column if not exists curriculum_lesson_id uuid
  references public.curriculum_lessons(id) on delete set null;

create index if not exists class_bookings_curriculum_lesson_student_status_idx
  on public.class_bookings(curriculum_lesson_id,student_id,status);

drop policy if exists "Users read visible lesson notes" on public.lesson_notes;
create policy "Users read visible lesson notes"
on public.lesson_notes for select to authenticated
using (
  private.can_access_student(student_id)
  and (
    author_id=(select auth.uid())
    or private.is_staff()
    or (
      visible_to_parent=true
      and booking_id is not null
      and exists (
        select 1 from public.class_bookings b
        where b.id=lesson_notes.booking_id
          and b.student_id=lesson_notes.student_id
          and b.status='completed'
      )
    )
  )
);

drop policy if exists curriculum_lessons_read on public.curriculum_lessons;
create policy curriculum_lessons_read
on public.curriculum_lessons for select to authenticated
using (
  private.is_staff()
  or private.current_role()='tutor'
  or (
    status='published'
    and exists (
      select 1 from public.class_bookings b
      where b.curriculum_lesson_id=curriculum_lessons.id
        and b.status='completed'
        and private.can_access_student(b.student_id)
    )
  )
);

drop policy if exists curriculum_documents_read on public.curriculum_documents;
create policy curriculum_documents_read
on public.curriculum_documents for select to authenticated
using (
  private.is_staff()
  or private.current_role()='tutor'
  or (
    status='published'
    and visible_to_learners=true
    and exists (
      select 1 from public.curricula c
      where c.id=curriculum_documents.curriculum_id and c.status='published'
    )
    and (
      lesson_id is null
      or exists (
        select 1 from public.class_bookings b
        where b.curriculum_lesson_id=curriculum_documents.lesson_id
          and b.status='completed'
          and private.can_access_student(b.student_id)
      )
    )
  )
);

drop policy if exists learnify_curriculum_storage_read on storage.objects;
create policy learnify_curriculum_storage_read
on storage.objects for select to authenticated
using (
  bucket_id='learnify-curriculum'
  and (
    private.is_management()
    or private.is_staff()
    or private.current_role()='tutor'
    or exists (
      select 1
      from public.curriculum_documents d
      join public.curricula c on c.id=d.curriculum_id
      where d.storage_bucket='learnify-curriculum'
        and d.storage_path=storage.objects.name
        and d.status='published'
        and d.visible_to_learners=true
        and c.status='published'
        and (
          d.lesson_id is null
          or exists (
            select 1 from public.class_bookings b
            where b.curriculum_lesson_id=d.lesson_id
              and b.status='completed'
              and private.can_access_student(b.student_id)
          )
        )
    )
  )
);
