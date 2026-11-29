# API & Repository Guide: DepartmentConnect

## Repositories
- `AuthRepository`: Supabase Auth sign up, sign in, sign out, password reset, profile fetching and updating.
- `ResourceRepository`: Supabase Storage binary upload to private bucket, metadata insertion, signed URL generation, approval/rejection RPC calls.
- `AnnouncementRepository`: Department and class announcements CRUD.
- `NotificationRepository`: Fetching notifications, marking as read, and Supabase Realtime Postgres Changes subscription.
