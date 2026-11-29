# Security Policies: DepartmentConnect

1. **Row Level Security (RLS)**:
   - Enabled on all tables (`profiles`, `classes`, `subjects`, `announcements`, `resources`, `approval_logs`, `notifications`, `admin_audit_logs`).
2. **Role Restrictions**:
   - Public registration forces `student` role via `handle_new_user` trigger.
   - Users cannot update their own `role` or `account_status`.
   - Only Chairperson can assign privileged roles (`assign_user_role` SECURITY DEFINER function).
3. **Storage Security**:
   - Private bucket `department-resources` blocks unauthenticated and unauthorized access.
   - Signed download URLs generated dynamically with expiration.
