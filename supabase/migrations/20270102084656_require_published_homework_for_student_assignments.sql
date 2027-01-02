drop policy if exists "Tutors create assignments for assigned students" on public.assignments;
create policy "Tutors create assignments for assigned students"
on public.assignments for insert to authenticated
with check (
  (
    private.is_management()
    or (
      tutor_id=(select auth.uid())
      and private.current_role()='tutor'
      and exists (
        select 1 from public.class_bookings b
        where b.id=assignments.booking_id
          and b.tutor_id=(select auth.uid())
          and b.student_id=assignments.student_id
      )
    )
  )
  and (
    curriculum_homework_set_id is null
    or exists (
      select 1 from public.curriculum_homework_sets h
      where h.id=assignments.curriculum_homework_set_id
        and h.status='published'
    )
  )
);

drop policy if exists "Tutors update own assignments" on public.assignments;
create policy "Tutors update own assignments"
on public.assignments for update to authenticated
using (
  private.is_management()
  or (tutor_id=(select auth.uid()) and private.current_role()='tutor')
)
with check (
  (
    private.is_management()
    or (
      tutor_id=(select auth.uid())
      and private.current_role()='tutor'
      and booking_id is not null
      and exists (
        select 1 from public.class_bookings b
        where b.id=assignments.booking_id
          and b.tutor_id=(select auth.uid())
          and b.student_id=assignments.student_id
      )
    )
  )
  and (
    curriculum_homework_set_id is null
    or exists (
      select 1 from public.curriculum_homework_sets h
      where h.id=assignments.curriculum_homework_set_id
        and h.status='published'
    )
  )
);