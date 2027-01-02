# Learnify production setup

This repository contains the public Learnify website and the Supabase-connected portal. Keep GitHub as the source of truth for website code. Do not add Supabase secret or service-role keys to this repository.

## Services

- Supabase project: `learnify-production`
- Project reference: `zfdlexobfbysavvbkntm`
- Project URL: `https://zfdlexobfbysavvbkntm.supabase.co`
- Region: Mumbai (`ap-south-1`)
- Public browser key: configured in `portal.html` and `script.js`. It is a publishable key; it is not a service-role key.
- Supabase Edge Function: `learnify-admin` (JWT verification enabled).

## Required one-time Supabase dashboard configuration

1. Open **Authentication → URL Configuration**:
   `https://supabase.com/dashboard/project/zfdlexobfbysavvbkntm/auth/url-configuration`
2. Set the Site URL to `https://learnifyme.com` once the domain is serving the site.
3. Add these exact redirect URLs:
   - `https://learnifyme.com/portal.html`
   - `https://www.learnifyme.com/portal.html`
   - `https://jayjain1611.github.io/learnify/portal.html` (temporary GitHub Pages testing)
4. Open **Authentication → Providers → Email** and confirm email/password signup is enabled. Keep email confirmation enabled.
5. Configure a production SMTP sender for the Learnify domain under **Authentication → SMTP Settings**. Verify the sender domain and test signup confirmation, password reset and invitations before inviting real users. The built-in email service may be rate-limited and is not the recommended production delivery path.

## Create the first Learnify administrator

Public sign-up deliberately creates only Student or Parent accounts. It does not allow anyone to choose Tutor, Manager, Counsellor or Admin.

1. Open the portal: `https://jayjain1611.github.io/learnify/portal.html` while using GitHub Pages, or `https://learnifyme.com/portal.html` after domain setup.
2. Create an account using the email address that should own the first administrator account. Complete the email confirmation and sign in once so its profile row is created.
3. In Supabase, open **SQL Editor**:
   `https://supabase.com/dashboard/project/zfdlexobfbysavvbkntm/sql/new`
4. Run this one-time statement, replacing the email with the exact address used in step 2:

   ```sql
   UPDATE public.profiles
   SET role = 'admin'
   WHERE lower(email) = lower('YOUR_ADMIN_EMAIL');
   ```

5. Sign out of the portal and sign in again. The account should now show the Administrator workspace.
6. Use **Team accounts** in the Admin workspace to invite students, parents, tutors, counsellors and managers. Invitation emails depend on SMTP being configured and delivered.

Do not expose a service-role key or use a browser-side role selector to create administrators. If the initial account is wrong, have an existing administrator correct it through the secured admin workflow or use the Supabase SQL Editor with care.

## Main workflows currently connected

- Email/password signup, sign-in, sign-out and password reset.
- Role-specific portal navigation.
- Website enquiry form saved to the `enquiries` table.
- Student/parent class requests.
- Manager/Admin tutor assignment and class confirmation, including a meeting URL and optional curriculum-lesson link.
- Tutor class completion and lesson summary notes; linked lesson notes and lesson-specific resources release to the student/linked parent only after status becomes `completed`.
- Tutor assignment creation, student text submissions and tutor grading.
- Attendance recording.
- Parent–student account linking.
- Invoices as billing records (not payment collection).
- Parent/student feedback after completed classes.
- Administrator invitations, role changes and audit records through the secured Edge Function.

## Still required before taking real customers

- Add the correct Learnify legal/business identity and a monitored privacy contact to `privacy.html`; have the notice and terms reviewed for the countries where Learnify will serve students.
- Configure SMTP and test all email flows.
- Complete the first Admin setup above.
- Run real end-to-end tests with separate Student, Parent, Tutor and Admin accounts.
- Set up a video provider (e.g. LiveKit, Daily or Zoom) for actual multi-user live lessons. The current `classroom.html` still provides local camera/microphone preview, screen sharing, a browser whiteboard and local chat only; it is not a multi-user meeting service.
- Choose and configure a payment provider with server-side webhooks before charging customers. Invoices in the portal are currently stored records only.
- Add file storage and access policies before enabling assignment attachments or student document uploads.
- Decide where enquiry notifications should go (CRM or a verified business inbox); enquiries currently save to the database and appear in the authorised staff portal, but no email notification is sent automatically.
- Add automated booking conflict checks, email reminders and timezone validation before relying on bookings operationally.
- Perform a full browser/device QA and verify the production domain and TLS after Hostinger hosting is configured.

## Curriculum Studio (new)

Open the portal as an Admin or Manager and select **Curriculum Studio**, or visit:

- `https://jayjain1611.github.io/learnify/curriculum-studio.html`
- `https://learnifyme.com/curriculum-studio.html` after the custom domain is configured.

The Studio is database-driven. It supports curriculum records, board/framework metadata, programme type, grade levels, units, subjects, topics, learning objectives, prerequisite vocabulary, lesson plans, mapped standards, assessments and a staff-only question bank. The persisted default academic policy is:

- Programme types: school curriculum and enrichment.
- Standard lesson duration: 60 minutes; deep mastery and flexible topic pacing.
- Teaching approach: concept-based, interactive and application-oriented.
- Homework after every class, adaptive time, mixed task types and three difficulty levels.
- Worked solutions released to students/parents after a submission is recorded.
- Lesson checks, topic tests and unit tests; aligned-plus standards coverage; detailed tutor guides.
- High-school pathway mode: both pathways.

Managers and administrators can create and publish curricula, units, topics, lessons and assessments. Student/parent accounts only receive published curriculum content. Question records and their correct answers are restricted to tutors and management; learner-facing assessment delivery and automated marking are a later workflow and are not yet enabled. Homework sets are created automatically for each new lesson. A homework set cannot be published until it has an adaptive expected completion time, all three difficulty bands, the four mixed task types and a worked solution for every item; a lesson that requires homework cannot be published until its homework set is published.

**PDF and resources:** The private `learnify-curriculum` Storage bucket accepts PDF, PNG and JPEG files up to 20 MB. Managers and administrators can upload resources or generate a PDF lesson plan from a saved lesson. Generated PDFs are uploaded and recorded in `curriculum_documents`; learner/parent downloads are enabled only when both the document and its parent curriculum are published and the document is marked visible to learners. For lesson-specific documents (`lesson_id` set), the related class booking must also be marked `completed`; general course resources (`lesson_id` null) follow the normal publication rules. Files are served using time-limited signed URLs, not public bucket URLs.

**Progressive release:** Admin/Manager links each confirmed booking to its curriculum lesson. Learners can see the published course outline (units/topics) but not the detailed lesson record, lesson notes or lesson-linked PDFs before the class. When the tutor marks that booking Completed, the matched learner and linked parent can access the lesson notes and attached resources. General course-wide resources without a lesson link retain the ordinary published visibility rules.

**Database tables added:** `curriculum_policy_settings`, `curricula`, `curriculum_standards`, `curriculum_units`, `curriculum_topics`, `curriculum_topic_standards`, `curriculum_lessons`, `curriculum_assessments`, `curriculum_questions`, `curriculum_documents`, `curriculum_homework_sets`, `curriculum_homework_items`, and `curriculum_homework_solutions`. `class_bookings.curriculum_lesson_id` links a class to its curriculum lesson. `assignments` can link a published homework set and the selected difficulty band. The Supabase Data API automatically exposes these database-backed endpoints subject to authenticated grants and Row Level Security. Current Supabase REST API guidance: https://supabase.com/docs/guides/api. Private Storage access uses RLS and signed URLs: https://supabase.com/docs/guides/storage/security/access-control.

**Academic policy and implementation documents:** See [ACADEMIC_POLICY.md](ACADEMIC_POLICY.md) for the formal Learnify policy and [CURRICULUM_IMPLEMENTATION_SPEC.md](CURRICULUM_IMPLEMENTATION_SPEC.md) for the database, workflow, security and QA specification.

**Homework delivery:** Tutors/Admins/Managers can attach a published curriculum homework set to a student assignment and choose Foundation, Grade-level, Advanced or Mixed. Students and linked parents see the assigned questions; worked solutions are released by database policy only after a submission is recorded. Fully automatic assignment creation after class completion is not yet enabled because bookings still need a curriculum-lesson link.

### Starter curriculum already loaded

The production database now contains **Learnify Mathematics — Grade 6** (`US-CCSS-MATH-G6-STARTER-2027`). It is saved as **Draft** for academic review, not learner-visible publication. The starter currently contains:

- 5 units covering ratios/proportional relationships, the number system, expressions/equations, geometry, and statistics/data distributions.
- 12 topics and 12 detailed 60-minute lesson plans.
- 29 Grade 6 Common Core standards mapped to the relevant topics.
- 5 practice assessments with 15 sample questions and staff-only answer keys.
- 12 Draft homework sets (one per lesson), with 72 tasks across three difficulty levels and 72 separately stored worked solutions.

The course outline follows the official Common Core Grade 6 overview and domain structure. It is a Learnify teaching plan organised around those standards, not an official Common Core publication. Review and add any state, district or school-specific requirements before changing the course to Published.

## Family accounts (multi-child)

One Parent login can be linked to multiple Student accounts through **Admin/Manager → Family links**. The parent portal now has an **All children / individual child** selector and filters bookings, assignments, visible lesson notes, invoices and feedback by the selected student. Class requests display the linked learner's name. The current data model expects each child to have a separate Student authentication account; a no-login child profile managed entirely by a parent has not yet been built. Use separate test accounts and link them through Family links before testing the parent dashboard.

## Data and access

All application tables in the exposed `public` schema have Row Level Security enabled. The database policies scope profiles, bookings, assignments, attendance, notes, feedback, enquiries and invoices by account role and student/parent/tutor relationships. The administrator Edge Function verifies the caller's signed-in identity and Admin role before using its server-side privileged key.

The database is new and initially contains no real students, tutors, bookings or invoices. The `subjects` catalogue has been seeded. Do not use real children's data for testing until the privacy notice, SMTP, access rules and user workflows have been reviewed and tested.
