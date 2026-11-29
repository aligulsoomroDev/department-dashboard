# DepartmentConnect - Supabase & Architecture Audit & Connection Plan

This document presents the results of **Task 1 (Inspect First)** and outlines the proposed **Task 2 (Prepare Supabase Connection)** and **Task 3 (Prepare Backend Structure)** for the **DepartmentConnect** Flutter project.

---

## 1. Audit Results (Task 1)

1. **Current Project Structure**:
   - Standard clean Flutter application boilerplate (`lib/main.dart`, `test/widget_test.dart`). No existing domain features or clean architecture folder structure (`core/`, `features/`) present.
2. **Existing Supabase Dependencies**:
   - `supabase_flutter` (`^2.8.0`) is added.
   - `flutter_riverpod` and `go_router` are not yet added to `pubspec.yaml`.
3. **Existing Authentication Implementation**:
   - None. Currently uses default counter demo app.
4. **Current Database Models**:
   - None.
5. **Existing Repositories & Providers**:
   - None.
6. **Existing Environment Configuration**:
   - None. Supabase URL and publishable key are currently hardcoded in `main.dart` from the initial setup step.
7. **Existing Screens & Role-Based Navigation**:
   - None beyond the default `MyHomePage`.

---

## 2. Proposed Connection & Architecture Plan (Tasks 2 & 3)

### Task 2: Secure Supabase Connection
- Refactor Supabase initialization to use compile-time environment variables (`--dart-define` or secure config) rather than hardcoded string literals:
  - `SUPABASE_URL`
  - `SUPABASE_PUBLISHABLE_KEY`
- Ensure service role keys, database passwords, or secret API keys are never requested or exposed.

### Task 3: Backend & Clean Architecture Directory Structure
We will set up the requested maintainable directory structure:

```text
lib/
├── core/
│   ├── config/       # Environment config, Supabase client provider
│   ├── services/     # Core services (storage, realtime, etc.)
│   └── errors/       # Failure & exception handling
└── features/
    ├── auth/         # Authentication (data, domain, presentation)
    ├── profiles/     # User profiles & roles
    ├── announcements/# Department announcements
    ├── resources/    # Shared files & links
    ├── approvals/    # Requests & approvals workflow
    ├── notifications/# Push/in-app notifications
    └── users/        # User management & directory
```

### Dependencies to Add in `pubspec.yaml`
- `flutter_riverpod` (State management & dependency injection)
- `go_router` (Role-based declarative navigation)
- `supabase_flutter` (Already added)

---

## User Review & Approval Required

> [!IMPORTANT]
> **No database records or fake users will be created.**
> **Existing files will not be overwritten.**

Please review this audit and connection plan. Once you approve, we will proceed with setting up the secure environment configuration, adding Riverpod and GoRouter, and establishing the feature folder structure.
