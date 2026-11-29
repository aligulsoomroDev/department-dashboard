# Database Relationships: DepartmentConnect

- `auth.users(id)` 1:1 `public.profiles(id)` via ON DELETE CASCADE.
- `classes(id)` 1:N `class_members(class_id)`.
- `profiles(id)` 1:N `class_members(user_id)`.
- `subjects(id)` 1:N `teacher_subjects(subject_id)`.
- `profiles(id)` 1:N `teacher_subjects(teacher_id)`.
- `profiles(id)` 1:N `announcements(author_id)`.
- `subjects(id)` 1:N `resources(subject_id)`.
- `profiles(id)` 1:N `resources(uploader_id)`.
- `resources(id)` 1:N `approval_logs(resource_id)`.
- `profiles(id)` 1:N `notifications(recipient_id)`.
