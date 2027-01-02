# Learnify Curriculum Implementation Specification

**Version:** 1.0  
**Date:** 2 January 2027  
**Status:** Implementation specification aligned to the owner-confirmed Academic Policy. No curriculum content is published by this specification.

## 1. Product goal

The Curriculum Studio is the academic source of truth for Learnify. Authoring should be database-driven. The assistant may create and revise curricula directly as Draft content, generate associated lesson plans, homework, assessments and resources, and return an approval report. Publication remains an explicit human approval action.

## 2. Authoring hierarchy

`Curriculum → Standards → Units → Topics → Lessons → Homework sets → Homework items and solutions`

Assessments and documents attach to the relevant topic, lesson or curriculum.

### Existing database entities

| Entity | Purpose |
|---|---|
| `curriculum_policy_settings` | Platform-wide academic defaults |
| `curricula` | Board/framework, grade band, programme, version and publication status |
| `curriculum_standards` | Framework standard codes and descriptions |
| `curriculum_units` | Subject, grade, sequence, outcomes and unit status |
| `curriculum_topics` | Topic objectives, vocabulary, prerequisites and estimated teaching time |
| `curriculum_topic_standards` | Topic-to-standard mappings |
| `curriculum_lessons` | Detailed 60-minute (default) lesson plans, teaching approach, sequence and homework requirement |
| `curriculum_assessments` | Diagnostic, practice, formative, summative and project assessments |
| `curriculum_questions` | Staff-managed assessment question bank and answer key |
| `curriculum_documents` | Uploaded/generated resources, visibility and publication state |
| `curriculum_homework_sets` | One homework set per lesson, adaptive expected time, instructions and status |
| `curriculum_homework_items` | Learner-facing tasks, difficulty band, task type, response type and marks |
| `curriculum_homework_solutions` | Separate correct answers, worked solutions and marking criteria |
| `assignments` | Student/tutor assignment record; optional link to a curriculum homework set and selected difficulty band |
| `assignment_submissions` | Student submission record used for marking and solution-release permission |

All exposed curriculum and homework tables have Row Level Security enabled. Correct homework solutions are stored separately from the learner-facing task prompts.

## 3. Policy-to-data mapping

The `curriculum_policy_settings` row with ID `default` stores the confirmed policy values, including:
- `instruction_depth = deep`
- `topic_pacing_policy = flexible`
- `homework_policy = adaptive`
- `homework_required_after_each_class = true`
- `homework_format = mixed`
- `answer_key_release_policy = after_submission`
- `assessment_rhythm = both`
- `differentiation_model = three_levels`
- `curriculum_alignment = aligned_plus`
- `tutor_guide_detail = detailed`

The task mix is represented by `concept_recall`, `fluency_practice`, `application` and `reasoning_challenge`. The three bands are `foundation`, `grade_level` and `advanced`.

## 4. Lesson and homework lifecycle

### 4.1 Lesson creation

When an authorised manager or administrator creates a lesson, the database creates a matching Draft homework set automatically. New lessons default to `homework_required = true` and `homework_minutes_mode = adaptive`.

### 4.2 Homework authoring

The Curriculum Studio lets authorised staff:
- Open a lesson's homework set.
- Set its title, learner instructions and expected minutes.
- Add tasks at Foundation, Grade-level and Advanced levels.
- Tag each task as concept recall, fluency, application or reasoning/challenge.
- Add a separate correct answer, worked solution and marking guidance.
- Keep the homework in Draft until it is reviewed.

The expected time is recorded per lesson/homework set. It is not a global fixed duration.

### 4.3 Publication controls

Database triggers enforce the core homework quality gate:
- A homework set cannot be published without an adaptive expected completion time and at least one task in each of the three difficulty bands.
- A mixed set must contain all four task types.
- Every task must have a worked solution.
- A lesson that requires homework cannot be published unless its homework set is published and all three bands are present.

No automatic publishing takes place. The Grade 6 Mathematics curriculum and its lessons/homework remain Draft.

### 4.4 Assignment and solution release

The Tutor/Admin/Manager assignment form supports selecting a published curriculum homework set and choosing Foundation, Grade-level, Advanced or Mixed difficulty. The assignment stores the selected homework-set ID and band.

The Student/Parent assignment view displays the learner-facing tasks for the assigned band. Homework solutions are available to tutors/management for preparation and marking. A student or linked parent can read worked solutions only after a submission record exists for that student's assignment.

**Class-to-lesson and notes release:** `class_bookings.curriculum_lesson_id` links a scheduled class to its curriculum lesson. Admin/Manager selects the lesson when confirming/assigning a booking. Tutor class completion changes the booking status to `completed`. RLS then releases learner-visible lesson notes (`lesson_notes`), the published lesson record and lesson-linked files only to the assigned student and linked parent for that booking. Lesson-specific curriculum documents must have `lesson_id` set; their Storage objects use the same completion check. Published unit/topic outline data can remain visible before class, but detailed lesson content remains locked. General resources with no `lesson_id` follow the normal curriculum publication rules.

**Remaining automation:** tutors still select a published homework set when creating a student assignment. Fully automatic homework assignment immediately after class completion needs the booking-to-homework assignment workflow, band selection rules and end-to-end validation.

## 5. Assessment implementation

The intended assessment sequence is:
1. Lesson-level understanding check / exit ticket.
2. Topic-level test at the completion of the topic.
3. Unit-level assessment at the completion of the unit.

Assessment records and staff-managed question bank are available. A full learner-facing assessment runner, automated objective marking, subjective marking workflow and reporting still need to be implemented and tested. Student-facing question delivery must never expose the protected answer key before the release condition.

## 6. Tutor workspace requirements

The detailed tutor guide should show:
- Learning objectives and prerequisites.
- Timed lesson phases and teaching notes.
- Explanations, worked examples, discussion prompts and activities.
- Common misconceptions and intervention prompts.
- Foundation, grade-level and advanced classwork.
- Lesson check and recorded outcome.
- Linked homework set, estimated time and selected band.
- Submission state, marking guidance and post-submission solutions.
- Notes for the next lesson and any recommended reteaching.

## 7. Assistant-led authoring and approval workflow

1. User provides curriculum request or change.
2. Assistant checks the selected board/framework, grade, course scope and policy.
3. Assistant prepares curriculum content and saves all new/changed records as Draft.
4. Assistant validates standards mapping, topic sequencing, lesson detail, homework coverage, answer keys, assessments and document permissions.
5. Assistant provides an approval report listing created/changed content, assumptions and unresolved questions.
6. Owner/academic lead replies with approval or revisions.
7. Only after explicit approval may the authorised user publish.
8. Material changes to live content should create a new curriculum version or draft revision rather than silently overwrite published records.

## 8. Current Grade 6 Mathematics pilot status

The production database contains the Draft curriculum `US-CCSS-MATH-G6-STARTER-2027`:

- 5 units.
- 12 topics.
- 29 Grade 6 Common Core standards mapped to topics.
- 12 lesson plans.
- 5 practice assessments and 15 sample assessment questions.
- 12 Draft homework sets (one per lesson).
- 72 homework tasks (6 per lesson: 2 Foundation, 2 Grade-level, 2 Advanced).
- 72 separate worked solutions.

For each homework set, the sample bank includes all four task types. No curriculum, lesson or homework set has been published.

The Grade 6 outline uses the US Common Core framework as a starter and must be reviewed for state/district additions before it is offered as a complete local course.

## 9. Security and QA requirements

- Continue using a publishable Supabase key in browser code only; never expose service-role or secret keys.
- Keep RLS enabled on exposed tables.
- Keep correct answers in separate protected tables.
- Do not grant public/anonymous access to curriculum answer keys or private resources.
- Test student, parent, tutor, manager and administrator access using separate accounts.
- Test that unassigned students cannot access another student's homework, submissions or solutions.
- Test that a student cannot see a solution before submission and can see it after a submission is recorded.
- Test that publishing fails for incomplete homework sets and for lessons without published homework.
- Test that a Draft curriculum remains invisible to learner accounts.
- Test that published lesson notes, lesson rows, PDFs and Storage files remain hidden before a linked booking is completed and become visible only to the assigned student and linked parent after completion.
- Validate generated PDFs and uploaded files using private Storage and signed URLs.

## 10. Outstanding work before full launch

- Complete automated homework assignment from a lesson-linked completed booking.
- Add lesson-to-booking mapping and robust rescheduling / class-completion handling.
- Author lesson-level understanding checks and unit-level tests in addition to the current topic practice assessments.
- Build an interactive learner assessment runner and marking/reporting workflows.
- Add and test learner-facing course-outline navigation (published unit/topic outline before class; detailed lesson notes/resources after completion).
- Add homework response models for multi-question tasks (current submission editor uses a general text response).
- Add true curriculum revision/version workflow and approval audit trail.
- Add end-to-end browser tests with separate parent, learner and tutor accounts.
- Complete SMTP, notifications, production privacy/legal review, domain QA and remaining launch checklist.
