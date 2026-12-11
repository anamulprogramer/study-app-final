# Study Buddy (Flutter + Supabase)

Tasks, calendar, Pomodoro timer and progress dashboard. Backend: Supabase (Auth + Postgres + RLS).

## Setup
1. Create a Supabase project. In SQL Editor run `supabase/schema.sql`.
2. (Optional, easier testing) Authentication > Providers > Email: disable "Confirm email".
3. In this folder generate platform folders once: `flutter create . --project-name study_buddy`
4. `flutter pub get`
5. Run:
   `flutter run --dart-define=SUPABASE_URL=https://xxxx.supabase.co --dart-define=SUPABASE_ANON_KEY=your_anon_key`
6. Tests: `flutter test`

Use the anon (public) key only. Row Level Security restricts every row to its owner.

## Structure
- `lib/models` Task model
- `lib/services` Supabase repository + offline cache (shared_preferences)
- `lib/providers` TaskProvider, TimerProvider, SettingsProvider
- `lib/screens` Auth, Home dashboard, Tasks, Task form, Calendar, Focus timer, Settings
- `supabase/schema.sql` tables, indexes, RLS policies

## Phase map
- Phase 1: shell + navigation + Home/Tasks/Calendar/Settings screens
- Phase 2: task CRUD, form validation, Provider state, local cache, calendar, timer
- Phase 3: dashboard (progress, overdue, focus minutes), search/filter, dark mode, unit tests, this documentation

## Known limits
- Offline mode is read-only (cached list); writes need a connection.
- Timer runs only while the app is open (no background notifications).
