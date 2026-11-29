# Database Schema: DepartmentConnect

## Tables & Fields

### `profiles`
- `id` UUID PRIMARY KEY REFERENCES auth.users(id)
- `full_name` TEXT NOT NULL
- `email` TEXT NOT NULL UNIQUE
- `role` user_role NOT NULL DEFAULT 'student'
- `department` TEXT NOT NULL
- `semester` INT
- `roll_number` TEXT
- `account_status` account_status_type NOT NULL DEFAULT 'active'
- `created_at`, `updated_at` TIMESTAMPTZ

### `classes`
- `id` UUID PRIMARY KEY
- `name`, `department` TEXT NOT NULL
- `semester` INT NOT NULL

### `class_members`
- `id` UUID PRIMARY KEY
- `class_id`, `user_id` UUID REFERENCES

### `subjects`
- `id` UUID PRIMARY KEY
- `name`, `code`, `department` TEXT NOT NULL
- `semester` INT NOT NULL

### `teacher_subjects`
- `id` UUID PRIMARY KEY
- `teacher_id`, `subject_id`, `class_id` UUID

### `announcements`
- `id` UUID PRIMARY KEY
- `title`, `body` TEXT NOT NULL
- `author_id` UUID REFERENCES profiles(id)
- `audience` audience_type NOT NULL

### `resources`
- `id` UUID PRIMARY KEY
- `title`, `description`, `storage_path`, `original_filename`, `mime_type` TEXT NOT NULL
- `file_size` BIGINT NOT NULL
- `subject_id`, `uploader_id`, `approved_by` UUID
- `status` resource_status NOT NULL DEFAULT 'pending'

### `approval_logs`
- `id` UUID PRIMARY KEY
- `resource_id`, `actor_id` UUID
- `action` approval_action NOT NULL

### `notifications`
- `id` UUID PRIMARY KEY
- `recipient_id` UUID NOT NULL
- `title`, `body` TEXT NOT NULL
- `notification_type` notification_type NOT NULL
- `read_at` TIMESTAMPTZ
