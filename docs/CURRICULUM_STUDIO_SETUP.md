# Learnify Curriculum Studio – setup and deployment

This implementation adds the first database-backed Curriculum Studio to the existing static Learnify site.

## What is included

- Supabase PostgreSQL schema for curriculum versions, standards, units, objectives, lessons, questions, assessments, documents, enrollments and student progress.
- Row Level Security (RLS) policies, a private Storage bucket and separate teacher-only answer-key storage.
- Grade 1 Common Core Mathematics standards seed data.
- Admin sign-in and Curriculum Studio UI.
- Admin creation of curriculum versions, units and lessons; curriculum publishing cascades to its units and lessons.
- Lesson-to-standard mapping.
- Manual PDF upload and signed-link access.
- Supabase Edge Function for generated lesson-plan PDFs.

## Architecture

The existing site remains HTML/CSS/JavaScript and can continue to be previewed with GitHub Pages. Supabase provides Auth, Postgres, Storage and Edge Functions. The browser uses only the Supabase public anon key; RLS is responsible for data permissions. The service-role key is used only inside the Edge Function and must never be added to the website.

## Setup

1. Create a Supabase project.
2. In Supabase **SQL Editor**, run migrations in filename order:
   - `supabase/migrations/202701020001_curriculum_schema.sql`
   - `supabase/migrations/202701020002_lesson_standards.sql`
   - `supabase/migrations/202701020003_protect_answer_keys.sql`
3. In **Authentication → Users**, create your administrator account.
4. In SQL Editor, grant that user the admin role (replace the UUID with the user's Auth ID):

   ```sql
   insert into public.user_roles (user_id, role)
   values ('YOUR_AUTH_USER_UUID', 'admin')
   on conflict do nothing;
   ```

5. Copy the Project URL and public anon key from **Project Settings → API** into `supabase-config.js`:

   ```js
   window.LEARNIFY_SUPABASE_CONFIG = {
     url: "https://YOUR_PROJECT_REF.supabase.co",
     anonKey: "YOUR_PUBLIC_ANON_KEY"
   };
   ```

   Never use the service-role key in this file.

6. Install the Supabase CLI, link the project and deploy the PDF function:

   ```bash
   supabase login
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy generate-curriculum-pdf
   ```

   Supabase provides `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` to deployed Edge Functions. Confirm these secrets are available in the function environment; never commit them to Git.

7. Open `curriculum-studio.html` on the deployed site and sign in with the administrator account.

## First test

1. Create a curriculum: Mathematics, Grade 1, standard pathway.
2. Add Unit 1 – Number Sense and Counting.
3. Add Lesson 1 – Introduction to numbers and counting.
4. Map the lesson to CCSS 1.NBT.1.
5. Generate the lesson PDF.
6. Upload a separate sample worksheet PDF manually.
7. Open both files from the Documents tab.
8. Publish only after checking content and permissions.

## Important security notes

- The Curriculum Studio is an admin-only interface. RLS is the actual security boundary; hiding UI is not security.
- Only an existing administrator should grant the first admin role.
- Do not expose service-role credentials in GitHub Pages or browser JavaScript.
- The current initial interface creates curriculum versions, units and lessons and uploads unit-level PDFs. Assessment/question authoring, teacher/student/parent screens and full student enrolment workflows are next implementation phases.
- Before handling real children’s information, configure production authentication, consent, privacy notices, retention and access policies for the countries where Learnify operates.
- The generated PDF function currently exports a lesson plan from the stored lesson fields. Worksheet and answer-key templates can be added as further document kinds after the question-bank editor is implemented.
