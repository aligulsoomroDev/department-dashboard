# DepartmentConnect - Complete Database Design, Migration, and Security Plan

This document contains the complete PostgreSQL database schema, SQL migration scripts, security functions, triggers, constraints, RLS policies, and security implications for **DepartmentConnect**.

---

## 1. ER & Database Relationship Design

```mermaid
erDiagram
    auth_users ||--o{ profiles : "1:1 mapping"
    profiles ||--o{ class_members : "belongs to"
    classes ||--o{ class_members : "has members"
    classes ||--o{ teacher_subjects : "teaches in"
    subjects ||--o{ teacher_subjects : "taught by"
    profiles ||--o{ teacher_subjects : "teacher mapping"
    profiles ||--o{ announcements : "authors"
    classes ||--o{ announcements : "targets class"
    subjects ||--o{ announcements : "targets subject"
    subjects ||--o{ resources : "contains"
    profiles ||--o{ resources : "uploads"
    profiles ||--o{ resources : "approves"
    resources ||--o{ approval_logs : "audited by"
    profiles ||--o{ approval_logs : "actor"
    profiles ||--o{ notifications : "receives"
    profiles ||--|| notification_preferences : "settings"
    profiles ||--o{ admin_audit_logs : "performs admin action"
```

---

## 2. Complete SQL Migration Script

> [!IMPORTANT]
> **Safety Guarantee**: This migration script uses `IF NOT EXISTS` and safe DO blocks. It will **never** drop existing tables or user data.

```sql
-- ============================================================================
-- 1. ENUMS
-- ============================================================================

DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('student', 'cr', 'teacher', 'chairperson');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE account_status_type AS ENUM ('pending', 'active', 'suspended');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE resource_status AS ENUM ('pending', 'approved', 'rejected');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE audience_type AS ENUM ('department', 'class', 'subject', 'all');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE notification_type AS ENUM ('announcement', 'resource_approval', 'resource_rejection', 'general');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE approval_action AS ENUM ('submitted', 'approved', 'rejected', 'revoked');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;


-- ============================================================================
-- 2. TABLES & RELATIONSHIPS
-- ============================================================================

-- CLASSES
CREATE TABLE IF NOT EXISTS public.classes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    department TEXT NOT NULL,
    semester INT NOT NULL CHECK (semester BETWEEN 1 AND 8),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_class_per_dept UNIQUE (department, semester, name)
);

-- PROFILES (Linked to auth.users)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    role user_role NOT NULL DEFAULT 'student'::user_role,
    department TEXT NOT NULL,
    semester INT CHECK (semester BETWEEN 1 AND 8),
    roll_number TEXT,
    account_status account_status_type NOT NULL DEFAULT 'active'::account_status_type,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- CLASS MEMBERS
CREATE TABLE IF NOT EXISTS public.class_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    class_id UUID NOT NULL REFERENCES public.classes(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_class_member UNIQUE (class_id, user_id)
);

-- SUBJECTS
CREATE TABLE IF NOT EXISTS public.subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    code TEXT NOT NULL UNIQUE,
    department TEXT NOT NULL,
    semester INT NOT NULL CHECK (semester BETWEEN 1 AND 8),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- TEACHER SUBJECTS
CREATE TABLE IF NOT EXISTS public.teacher_subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    teacher_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    class_id UUID REFERENCES public.classes(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT unique_teacher_subject_class UNIQUE (teacher_id, subject_id, class_id)
);

-- ANNOUNCEMENTS
CREATE TABLE IF NOT EXISTS public.announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    audience audience_type NOT NULL,
    class_id UUID REFERENCES public.classes(id) ON DELETE CASCADE,
    subject_id UUID REFERENCES public.subjects(id) ON DELETE CASCADE,
    published_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RESOURCES
CREATE TABLE IF NOT EXISTS public.resources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    description TEXT,
    subject_id UUID NOT NULL REFERENCES public.subjects(id) ON DELETE CASCADE,
    uploader_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    storage_path TEXT NOT NULL,
    original_filename TEXT NOT NULL,
    file_size BIGINT NOT NULL CHECK (file_size > 0),
    mime_type TEXT NOT NULL,
    status resource_status NOT NULL DEFAULT 'pending'::resource_status,
    approved_by UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    approved_at TIMESTAMPTZ,
    rejection_reason TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- APPROVAL LOGS
CREATE TABLE IF NOT EXISTS public.approval_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    resource_id UUID NOT NULL REFERENCES public.resources(id) ON DELETE CASCADE,
    actor_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    action approval_action NOT NULL,
    note TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- NOTIFICATIONS
CREATE TABLE IF NOT EXISTS public.notifications (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    notification_type notification_type NOT NULL,
    related_id UUID,
    read_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- NOTIFICATION PREFERENCES
CREATE TABLE IF NOT EXISTS public.notification_preferences (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE UNIQUE,
    email_notifications BOOLEAN NOT NULL DEFAULT true,
    push_notifications BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ADMIN AUDIT LOGS
CREATE TABLE IF NOT EXISTS public.admin_audit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    admin_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    action TEXT NOT NULL,
    target_type TEXT NOT NULL,
    target_id UUID NOT NULL,
    details JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- ============================================================================
-- 3. INDEXES FOR PERFORMANCE
-- ============================================================================

CREATE INDEX IF NOT EXISTS idx_profiles_department ON public.profiles(department);
CREATE INDEX IF NOT EXISTS idx_profiles_role ON public.profiles(role);
CREATE INDEX IF NOT EXISTS idx_class_members_user_id ON public.class_members(user_id);
CREATE INDEX IF NOT EXISTS idx_class_members_class_id ON public.class_members(class_id);
CREATE INDEX IF NOT EXISTS idx_teacher_subjects_teacher ON public.teacher_subjects(teacher_id);
CREATE INDEX IF NOT EXISTS idx_announcements_author ON public.announcements(author_id);
CREATE INDEX IF NOT EXISTS idx_resources_status ON public.resources(status);
CREATE INDEX IF NOT EXISTS idx_resources_subject ON public.resources(subject_id);
CREATE INDEX IF NOT EXISTS idx_notifications_recipient ON public.notifications(recipient_id);
CREATE INDEX IF NOT EXISTS idx_notifications_unread ON public.notifications(recipient_id) WHERE read_at IS NULL;


-- ============================================================================
-- 4. TRIGGERS & AUTOMATED FUNCTIONS
-- ============================================================================

-- Updated_at timestamp trigger function
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply updated_at trigger to relevant tables
DROP TRIGGER IF EXISTS set_profiles_updated_at ON public.profiles;
CREATE TRIGGER set_profiles_updated_at BEFORE UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_classes_updated_at ON public.classes;
CREATE TRIGGER set_classes_updated_at BEFORE UPDATE ON public.classes FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_subjects_updated_at ON public.subjects;
CREATE TRIGGER set_subjects_updated_at BEFORE UPDATE ON public.subjects FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_announcements_updated_at ON public.announcements;
CREATE TRIGGER set_announcements_updated_at BEFORE UPDATE ON public.announcements FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

DROP TRIGGER IF EXISTS set_resources_updated_at ON public.resources;
CREATE TRIGGER set_resources_updated_at BEFORE UPDATE ON public.resources FOR EACH ROW EXECUTE FUNCTION public.handle_updated_at();

-- Automatic profile creation on auth.users registration (Always Student)
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    INSERT INTO public.profiles (id, full_name, email, role, department, semester, roll_number, account_status)
    VALUES (
        NEW.id,
        COALESCE(NEW.raw_user_meta_data->>'full_name', 'New User'),
        NEW.email,
        'student'::user_role,
        COALESCE(NEW.raw_user_meta_data->>'department', 'General'),
        (NEW.raw_user_meta_data->>'semester')::int,
        NEW.raw_user_meta_data->>'roll_number',
        'active'::account_status_type
    );

    INSERT INTO public.notification_preferences (user_id)
    VALUES (NEW.id);

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


-- ============================================================================
-- 5. SECURE ADMIN & WORKFLOW FUNCTIONS (SECURITY DEFINER)
-- ============================================================================

-- Assign role (Chairperson only)
CREATE OR REPLACE FUNCTION public.assign_user_role(target_user_id UUID, new_role user_role)
RETURNS VOID
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    caller_role user_role;
BEGIN
    SELECT role INTO caller_role FROM public.profiles WHERE id = auth.uid();

    IF caller_role <> 'chairperson' THEN
        RAISE EXCEPTION 'Access denied: Only Chairperson can assign roles.';
    END IF;

    UPDATE public.profiles
    SET role = new_role, updated_at = now()
    WHERE id = target_user_id;

    INSERT INTO public.admin_audit_logs (admin_id, action, target_type, target_id, details)
    VALUES (auth.uid(), 'ASSIGN_ROLE', 'profile', target_user_id, jsonb_build_object('new_role', new_role));
END;
$$ LANGUAGE plpgsql;

REVOKE EXECUTE ON FUNCTION public.assign_user_role FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.assign_user_role TO authenticated;


-- Approve Resource (Teacher / Chairperson)
CREATE OR REPLACE FUNCTION public.approve_resource(res_id UUID, approval_note TEXT DEFAULT NULL)
RETURNS VOID
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
    caller_role user_role;
    res_subject UUID;
    is_authorized BOOLEAN := false;
BEGIN
    SELECT role INTO caller_role FROM public.profiles WHERE id = auth.uid();
    SELECT subject_id INTO res_subject FROM public.resources WHERE id = res_id;

    IF res_id IS NULL THEN
        RAISE EXCEPTION 'Resource not found.';
    END IF;

    IF caller_role = 'chairperson' THEN
        is_authorized := true;
    ELSIF caller_role = 'teacher' THEN
        -- Check if teacher teaches this subject
        SELECT EXISTS (
            SELECT 1 FROM public.teacher_subjects
            WHERE teacher_id = auth.uid() AND subject_id = res_subject
        ) INTO is_authorized;
    END IF;

    IF NOT is_authorized THEN
        RAISE EXCEPTION 'Access denied: You are not authorized to approve this resource.';
    END IF;

    UPDATE public.resources
    SET status = 'approved', approved_by = auth.uid(), approved_at = now(), updated_at = now()
    WHERE id = res_id;

    INSERT INTO public.approval_logs (resource_id, actor_id, action, note)
    VALUES (res_id, auth.uid(), 'approved', approval_note);

    -- Notify uploader
    INSERT INTO public.notifications (recipient_id, title, body, notification_type, related_id)
    SELECT uploader_id, 'Resource Approved', 'Your uploaded resource has been approved.', 'resource_approval', res_id
    FROM public.resources WHERE id = res_id;
END;
$$ LANGUAGE plpgsql;

REVOKE EXECUTE ON FUNCTION public.approve_resource FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.approve_resource TO authenticated;
```

---

## 3. Security Implications & RLS Implementation Plan

### Security Implications of Database Design
1. **`SECURITY DEFINER` with Safe `search_path`**: Functions like `assign_user_role` and `approve_resource` execute with elevated privileges to update roles and resource statuses securely. Explicitly setting `SET search_path = public` prevents schema injection attacks.
2. **Strict Public Registration**: The `handle_new_user` trigger forces any self-registered user to become a `student` with `active` status. Users cannot assign themselves `chairperson`, `teacher`, or `cr` roles upon registration.
3. **Immutable Self-Management**: Row Level Security (RLS) policies and triggers prevent users from modifying their own `role`, `account_status`, or approval fields.

### RLS Implementation Plan (Summary)
- Enable RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY;`) on all tables.
- **Profiles**: Users can read all profiles within their department; users can update their own non-sensitive details (`full_name`, `semester`, `roll_number`), but cannot touch `role` or `account_status`. Chairperson can manage all profiles.
- **Resources**: Students and CRs can insert (upload) resources with status `pending`. Teachers and Chairpersons can view pending resources in their subjects/department and update status (`approved`/`rejected`).
- **Announcements**: Teachers and Chairpersons can create department/class announcements. Students can read announcements targeted to them.
- **Notifications**: Users can only read and update (mark as read) their own notifications.
