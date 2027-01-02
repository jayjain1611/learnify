alter table public.curriculum_documents
add constraint curriculum_documents_answer_key_staff_only
check (document_type <> 'answer_key' or visible_to_learners = false);