# Phase 2 Foundation Implementation Plan

> Executed natively in session (superpowers:executing-plans).

**Goal:** monorepo, theme, English/Arabic, routing, schema with RLS and seed, auth and profile.

**Spec:** `../specs/2026-12-04-gymroam-phase1-plan.md` (approved, with the proposals for Q1-Q5).

## Global Constraints

- Flutter 3.50.1, Dart 3.14.0. Riverpod, go_router, freezed.
- Money is integer fils; timestamps UTC; day boundaries Asia/Dubai.
- RLS on every table. Roles are never writable by their owner.
- All UI text from ARB files (en, ar). Touch targets at least 48 px. Dark-first navy and lime.
- No secrets in the repo; `.env.example` only. Config comes from `--dart-define-from-file`.
- No commits until the user asks.
- Without Docker: database tests run on PGlite + PostGIS with a stub `auth`/`storage` schema; CI repeats them against a real Supabase stack.

## Review Focus

- A member updates their own `role` or another member's row: rejected.
- Date of birth exactly 18 years ago today (Dubai) is accepted; one day younger is rejected.
- Missing Supabase config: the app shows a clear setup screen, not a crash.
- Network failure while loading the profile: error state with retry.
- Arabic locale: layout mirrors and no English strings remain.

## Tasks

### 1. Workspace
Files: `pubspec.yaml` (workspace), `apps/{member_app,gym_scanner,web_portal}`, `packages/{core,design_system,localization,domain_models,supabase_client}`, `.gitignore`, `.env.example`, `analysis_options.yaml`.
Check: `flutter pub get`, `flutter analyze` clean.

### 2. core and domain_models
Produces: `AppConfig.fromEnvironment()` (`isConfigured`), `AppFailure {network, auth, validation, unknown}`, `bool isAdult(DateTime dob, DateTime nowUtc)`, `formatAed(int fils, String locale)`, `enum UserRole`, `enum Gender`, freezed `Profile` (`isComplete`, `hasPhoto`).
Tests: age boundary around Dubai midnight; fils formatting; Profile JSON round trip.

### 3. design_system and localization
Produces: `AppTheme.dark()`, `AppTheme.light()`, `StateView.loading/empty/error/offline`, `AppLocalizations` (en, ar).
Tests: button height >= 48; each StateView renders; ARB files have identical keys; contrast of text on background >= 4.5.

### 4. Database
Files: `supabase/migrations/0001_schema.sql`, `0002_rls.sql`, `0003_storage.sql`, `supabase/seed.sql`, `supabase/tests/*.test.ts`.
Produces: all spec tables; `current_role_name()`, `staff_gym_ids()`, `manager_gym_ids()`; `accept_consents(p_versions jsonb)`; profile trigger on new auth user.
Tests: RLS enabled on every public table; per-role reads and writes for all five roles; role self-change rejected; under-18 rejected; seed has 4 plans (Corporate inactive) and 3 gyms in each of 7 Emirates.

### 5. Auth and profile (member_app)
Produces: `AuthRepository` (`signInWithEmail`, `signUpWithEmail`, `sendPhoneOtp`, `verifyPhoneOtp`, `signInWithProvider`, `signOut`), `ProfileRepository` (`load`, `save`, `uploadPhoto`, `acceptConsents`), `String? redirectFor(SessionState state, String location)`.
Order of gates: signed out -> sign-in; no verified phone -> phone; incomplete profile -> setup; no consents -> waiver; else home. Photo is not a gate (spec C2).
Tests: redirect table; sign-in, profile setup and waiver widget tests with fake repositories; error and Arabic cases.

### 6. Scanner and portal shells
Sign-in plus role gate: scanner admits gym_staff/gym_manager; portal admits gym_manager/company_admin/platform_admin with a placeholder area each.
Tests: wrong role sees "no access".

### 7. CI and docs
`.github/workflows/ci.yml` (format, analyze, flutter test, database tests, `supabase start` + reset), `README.md`.
Check: every command in the README runs locally, or is marked as needing Docker or the Android SDK.
