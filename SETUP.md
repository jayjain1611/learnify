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
- Manager/Admin tutor assignment and class confirmation, including a meeting URL.
- Tutor class completion and lesson summary notes.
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

## Data and access

All application tables in the exposed `public` schema have Row Level Security enabled. The database policies scope profiles, bookings, assignments, attendance, notes, feedback, enquiries and invoices by account role and student/parent/tutor relationships. The administrator Edge Function verifies the caller's signed-in identity and Admin role before using its server-side privileged key.

The database is new and initially contains no real students, tutors, bookings or invoices. The `subjects` catalogue has been seeded. Do not use real children's data for testing until the privacy notice, SMTP, access rules and user workflows have been reviewed and tested.
