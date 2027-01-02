# Learnify Website Preview

A responsive multi-page website for Learnify, a personalised online tutoring brand.

## Pages
- Home: `index.html`
- Mathematics: `mathematics.html`
- Science: `science.html`
- About: `about.html`
- Contact: `contact.html`
- Privacy notice: `privacy.html`

## Design
- Responsive, mobile-friendly layout
- Learnify navy / teal / mint brand palette
- Subject dropdown navigation and mobile menu
- Subject and grade discovery sections
- Three-step tutoring journey
- Parent enquiry form preview and FAQ accordion

## Important before launch
- The enquiry form is a front-end preview only. It does not send or store submissions. Connect a secure form provider or CRM and test it before collecting enquiries.
- Replace or verify all imagery, contact information, programme availability and tutor details.
- Add genuine testimonials and verified tutor credentials only after obtaining permission and evidence.
- Review the privacy notice and applicable child-data requirements for each market.
- GitHub Pages is being used as a temporary preview. Choose suitable production hosting before commercial launch.

## GitHub Pages preview
In repository Settings → Pages, select Deploy from a branch, choose `main` and `/(root)`, then save.


## Curriculum Studio (admin preview)

A database-backed curriculum workspace is available at `curriculum-studio.html`.
It uses Supabase for authentication, PostgreSQL, private PDF storage and PDF-generation Edge Functions.

See [Curriculum Studio setup](docs/CURRICULUM_STUDIO_SETUP.md) before using it. The page will not connect until a Supabase project is configured in `supabase-config.js` and the listed SQL migrations and Edge Function are deployed. Never put a Supabase service-role key in browser code.
