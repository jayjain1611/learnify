-- Link individual lessons to one or more academic standards.
create table if not exists public.lesson_standards (
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  standard_id uuid not null references public.standards(id) on delete cascade,
  primary key (lesson_id, standard_id)
);
alter table public.lesson_standards enable row level security;
drop policy if exists "lesson standard access" on public.lesson_standards;
create policy "lesson standard access" on public.lesson_standards
for select to authenticated using (public.can_access_lesson(lesson_id));
drop policy if exists "admins manage lesson standards" on public.lesson_standards;
create policy "admins manage lesson standards" on public.lesson_standards
for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));
