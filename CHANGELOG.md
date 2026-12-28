# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [80d8470] - 2026-12-28 20:52:10 IST

- **Progression**: `7d0b418` --> `886c7b8` --> `80d8470`
- **Old Commit Hash**: `7d0b418`
- **New Commit Hash**: `80d8470`
- **Timestamp (IST)**: `2026-12-28 20:52:10 IST`
- **Commit Message**: `chore(logs): add session keylogger log files`

### Progression Summary
Added the three session keylogger log files (`2026-12-28__18-36-10.log`, `2026-12-28__19-01-15.log`, `2026-12-28__20-01-16.log`) under `setup/keylogger/Windows/logs/` (+94 lines).
Recorded the full session log history in the repository as requested.

### Keylogger Report
`setup/keylogger/Windows/logs/` now tracks the three `.log` files from this build session (18:36 IST through 20:51 IST).
They capture the prompts and confirmations used to build, test, document, and push RemindMeThere.

---

## [7d0b418] - 2026-12-28 20:50:10 IST

- **Progression**: `53d3f50` --> `11c8255` --> `7d0b418`
- **Old Commit Hash**: `53d3f50`
- **New Commit Hash**: `7d0b418`
- **Timestamp (IST)**: `2026-12-28 20:50:10 IST`
- **Commit Message**: `docs(readme): document RemindMeThere parameters, coding sequence, technical/user aspects and outcomes`

### Progression Summary
Updated root `README.md` (+71 / -1 lines) with complete documentation for RemindMeThere.
Added sections covering Name of the App, Parameters, Sequence of Coding, Technical Aspects, End User Aspects, and Outcomes.
Summarized the verified 16/16 test suite, 0-error analyzer result, and 51.0 MB Android release APK output.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__20-01-16.log` (696 bytes) covers this session in VS Code.
It records the session leading up to the request to document and commit the README with app name, parameters, sequence of coding, technical aspects, end user aspects, and outcomes.
All documentation edits were generated via the assistant and committed cleanly.

---

## [53d3f50] - 2026-12-28 20:43:05 IST

- **Progression**: `2b7e091` --> `19da708` --> `53d3f50`
- **Old Commit Hash**: `2b7e091`
- **New Commit Hash**: `53d3f50`
- **Timestamp (IST)**: `2026-12-28 20:43:05 IST`
- **Commit Message**: `feat(settings,storage,release): add complete settings, offline persistence, UI polish and Android release config`

### Progression Summary
Completed `SettingsScreen` with theme selection, notification preferences, location settings, privacy info, and app info, linked from `ProfileScreen` across 10 files (+883 / -136 lines).
Implemented `PrefsLocalStorageService` backed by `shared_preferences` for offline persistence of reminders, places, and settings across restarts.
Polished `MainShell` startup loading indicator, `ProfileScreen` responsive layout and avatar action, and removed an unused variable in `DashboardScreen`.
Configured `android:label="RemindMeThere"` in `AndroidManifest.xml`, verified all 16 tests pass, and built `build/app/outputs/flutter-apk/app-release.apk` (51.0 MB).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__20-01-16.log` (696 bytes) covers this session through 20:42 IST in VS Code.
It records pasting the prompts for settings, offline local storage, full app testing, UI polish, and Android release APK build, followed by typing the request to commit all files to the repo.
No sensitive browser sign-in input is reproduced here; all Flutter source edits were generated via the assistant and verified with `flutter analyze`, `flutter test`, and `flutter build apk --release`.

---

## [2b7e091] - 2026-12-28 20:16:30 IST

- **Progression**: `5b7e722` --> `87b4a84` --> `2b7e091`
- **Old Commit Hash**: `5b7e722`
- **New Commit Hash**: `2b7e091`
- **Timestamp (IST)**: `2026-12-28 20:16:30 IST`
- **Commit Message**: `feat(notifications,shared,analytics,calendar): add local notifications, shared reminders, categories, analytics and calendar`

### Progression Summary
Added Android `POST_NOTIFICATIONS` permission and upgraded `NotificationService` with permission handling, arrival/departure alerts, and notification tap navigation in `MainShell` across 13 files (+1,381 / -50 lines).
Built `SharedReminder` and `SharedRemindersScreen` with shareable invite codes, ownership filters, and status badges in Demo Mode.
Updated `ReminderCategory` with Shopping, College, Work, Health, Personal, and Travel icons and colors across forms and reminder cards.
Created `AnalyticsScreen` (summary cards, completion ring chart, category bar chart) and `CalendarScreen` (date picker, view, pre-filled add, and edit), with all 14 tests passing.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__20-01-16.log` (189 bytes) covers this session through 20:16 IST.
It records pasting the prompts for local notifications, shared reminders, categories, analytics dashboard, and calendar screen, followed by typing the request to push all files to the repo.
All Flutter source edits were generated via the assistant and verified with `flutter test`.

---

## [5b7e722] - 2026-12-28 20:05:38 IST

- **Progression**: `69be4ff` --> `a98c2dc` --> `5b7e722`
- **Old Commit Hash**: `69be4ff`
- **New Commit Hash**: `5b7e722`
- **Timestamp (IST)**: `2026-12-28 20:05:38 IST`
- **Commit Message**: `feat(location,geofence): add permissions, LocationService, Google Maps and geofence radius`

### Progression Summary
Added Android location permissions (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`) and `LocationPermissionService` + `LocationPermissionBanner` with rationale dialog and denied/permanentlyDenied handling across 15 files (+1,294 / -158 lines).
Implemented `LocationService` (`SafeLocationService`) and `MapScreen` current-location card displaying address and coordinates with loading and error states.
Integrated `google_maps_flutter` with `InteractiveMapPicker` and marker selection to save reminder places.
Added battery-conscious `GeofenceService` (`balancedPower`, `lowPower`, `highAccuracy`), Haversine arrive/leave evaluation, configurable `radiusMeters` on `Reminder`, and a 5-minute duplicate-trigger cooldown, with all 10 tests passing.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__20-01-16.log` (74 bytes) and `2026-12-28__19-01-15.log` (1.77 KB) cover this session through 20:05 IST.
They record pasting the location, Google Maps, geofence, and configurable-radius prompts, followed by typing the request to push all files to the repo.
All Flutter source edits were generated via the assistant and verified with `flutter test`.

---

## [69be4ff] - 2026-12-28 19:47:30 IST

- **Progression**: `64052ba` --> `9bd9314` --> `69be4ff`
- **Old Commit Hash**: `64052ba`
- **New Commit Hash**: `69be4ff`
- **Timestamp (IST)**: `2026-12-28 19:47:30 IST`
- **Commit Message**: `feat(dashboard,reminders): add responsive dashboard, CRUD, search and filters`

### Progression Summary
Rebuilt `DashboardScreen` with a personalized welcome banner, full date, location status card, responsive 2x2/4x1 statistics and quick action grids across 12 files (+2,216 / -224 lines).
Added `AddEditReminderScreen` with complete form validation, date/time pickers, location selection, priority/category chips, and `ReminderPriority` + `scheduledAt` model support.
Upgraded `ReminderCard` with priority accent bar, schedule/location/priority chips, and action menu for edit, complete/restore (with Undo), and delete (with confirmation dialog).
Implemented `ReminderFilter` and `MyRemindersScreen` search plus filters for All/Pending/Completed, High Priority, Location, and Date, with all 7 tests passing.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__19-01-15.log` (1.39 KB) covers this session through 19:47 IST in VS Code.
It records pasting the prompts for the responsive dashboard, add reminder form, reminder list cards, CRUD actions, and search/filters, followed by typing the request to push all files to the repo.
All Flutter source edits were generated via the assistant and verified with `flutter test`.

---

## [64052ba] - 2026-12-28 19:35:44 IST

- **Progression**: `3d40648` --> `5a4ef22` --> `64052ba`
- **Old Commit Hash**: `3d40648`
- **New Commit Hash**: `64052ba`
- **Timestamp (IST)**: `2026-12-28 19:35:44 IST`
- **Commit Message**: `feat(auth,profile): add login, registration, Demo Mode auth service, and profile screen`

### Progression Summary
Upgraded `LoginScreen` with full email/password validation, show/hide password toggle, remember me, forgot password dialog, and ambient blue/purple styling across 11 files (+2,124 / -219 lines).
Added `RegisterScreen` with full name, email, password strength meter, confirm password validation, and bidirectional links with `LoginScreen`.
Implemented `AuthUser`, `AuthService`/`DemoAuthService` (clearly labelled Demo Mode that never stores passwords), and `AuthProvider`, wired through `SplashScreen` to `ProfileScreen`.
Enhanced `ProfileScreen` and `AppSettings` with avatar/initials, stats strip, theme switcher, notification preferences, trigger radius selector, clear local data, and logout confirmation, with 4 passing tests.

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__19-01-15.log` (1.26 KB) covers this session through 19:35 IST in VS Code and Chrome.
It records pasting feature prompts for auth and profile updates, continuing the session, and typing the request to push all files to GitHub.
No sensitive browser sign-in input is reproduced here; all Flutter source edits were generated via the assistant and verified with `flutter test`.

---

## [3d40648] - 2026-12-28 19:17:52 IST

- **Progression**: `050b375` --> `3d40648`
- **Old Commit Hash**: `050b375`
- **New Commit Hash**: `3d40648`
- **Timestamp (IST)**: `2026-12-28 19:17:52 IST`
- **Commit Message**: `feat(app): scaffold RemindMeThere with theme, 5-tab nav, splash and login`

### Progression Summary
Scaffolded the RemindMeThere Flutter app in `Source-Code/` (`remind_me_there`, Android + Web) with 66 files and 3,896 insertions.
Created the organized `lib/` architecture covering `models/`, `providers/`, `screens/`, `services/`, `theme/`, `utils/`, and `widgets/`.
Built a blue, white, and purple Material 3 light/dark theme with rounded cards, smooth shadows, and a 5-tab navigation shell (Dashboard, Reminders, Map, Shared, Profile).
Added the reusable `BrandLogo`, animated pulsing `SplashScreen`, matching `LoginScreen`, and widget tests passing with `flutter test` (0 errors, 0 warnings in `flutter analyze`).

### Keylogger Report
`setup/keylogger/Windows/logs/2026-12-28__19-01-15.log` (733 bytes) covers this session between 19:01 and 19:17 IST.
It records pasting prompts in VS Code, creating the `test-app-development` repository in Chrome, typing the request to push the files, and confirming with `yes`.
No manual code edits were logged; the source files were generated via the assistant and verified with `flutter analyze` and `flutter test`.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
