# RemindMeThere

A modern, offline-first Flutter mobile and web application for location-based reminders.

---

## 1. Name of the App

- **App Name:** RemindMeThere
- **Package / Application ID:** `com.example.remind_me_there`
- **Version:** `1.0.0+1`
- **Platforms:** Android & Web

---

## 2. Parameters

| Parameter | Value / Configuration |
| :--- | :--- |
| **Flutter / Dart SDK** | Flutter `3.50.4` (`stable`), Dart `^3.14.4` |
| **UI Framework** | Material 3 (`lightTheme` & `darkTheme` in blue, white, and purple) |
| **Key Dependencies** | `google_maps_flutter: ^2.10.0`, `shared_preferences: ^2.3.5`, `cupertino_icons: ^1.0.8` |
| **Android Permissions** | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, `POST_NOTIFICATIONS` |
| **Geofence Radius Range** | `50 m` – `2000 m` (default `200 m`; presets `100 m`, `200 m`, `500 m`, `1000 m`) |
| **Monitoring Modes** | `balancedPower` (`100 m` / `60s`), `lowPower` (`250 m` / `3m`), `highAccuracy` (`25 m` / `15s`) |
| **Duplicate Trigger Guard** | `5 minutes` cooldown per reminder |
| **Categories** | Shopping, College, Work, Health, Personal, Travel |

---

## 3. Sequence of Coding

1. **Template Audit & Project Structure** — Audited `Common-Template/`, scaffolded `Source-Code/` with `flutter create`, and organized `lib/` into `models/`, `providers/`, `screens/`, `services/`, `theme/`, `utils/`, and `widgets/`.
2. **Theme System** — Built `AppColors`, `AppSpacing`, `AppRadius`, `AppShadows`, `AppTextStyles`, and `AppTheme` (light & dark Material 3).
3. **Navigation Shell** — Implemented `MainShell` and `AppBottomNav` with 5 sections (**Dashboard**, **Reminders**, **Map**, **Shared**, **Profile**) and smooth fade/slide transitions.
4. **Splash & Authentication** — Built `BrandLogo`, animated pulsing `SplashScreen`, validated `LoginScreen` & `RegisterScreen` with password strength meter, and `DemoAuthService` + `AuthProvider` (no passwords stored).
5. **User Profile & Responsive Dashboard** — Built `ProfileScreen` (avatar, stats, theme, preferences, logout) and responsive `DashboardScreen` (greeting, date, location status, statistics, quick actions).
6. **Reminder CRUD, Search & Filters** — Built `AddEditReminderScreen` with complete form validation, rich `ReminderCard`, edit/delete (with confirmation)/complete/restore (with Undo), and `ReminderFilter` (search, status, high priority, location, date).
7. **Location, Google Maps & Geofencing** — Added Android permissions, `LocationPermissionService` & `LocationPermissionBanner`, `LocationService`, `InteractiveMapPicker` (`google_maps_flutter`), `SimulatedGeofenceService` (Haversine + cooldown), and configurable reminder radius.
8. **Notifications, Shared Reminders, Analytics & Calendar** — Added `NotificationService` (permissions, alerts, tap navigation), `SharedRemindersScreen` (invite codes & ownership), `AnalyticsScreen` (ring & category charts), and `CalendarScreen`.
9. **Settings, Offline Storage & Release** — Completed `SettingsScreen`, implemented `PrefsLocalStorageService` (`shared_preferences`), polished UI/loading states, ran `flutter analyze` & `flutter test`, and built the Android release APK.

---

## 4. Technical Aspects

- **Architecture:** Clean separation of concerns across `models/`, `services/`, `providers/` (`ChangeNotifier`), `screens/`, `widgets/`, `theme/`, and `utils/`.
- **Offline-First Persistence:** `PrefsLocalStorageService` serializes reminders, saved places, and user settings to `SharedPreferences` JSON keys (`rmt_reminders_v1`, `rmt_places_v1`, `rmt_settings_v1`), preserving data across app restarts.
- **Authentication:** `AuthService` abstraction with `DemoAuthService` for local/offline use without Firebase configuration; validates inputs and intentionally never stores passwords.
- **Geofencing & Location:** `LocationPermissionService` handles `unknown`, `granted`, `denied`, `permanentlyDenied`, and `serviceDisabled` states safely. `SimulatedGeofenceService` evaluates Haversine distances and prevents duplicate triggers with a 5-minute cooldown.
- **Notifications:** `NotificationService` emits display and tap streams, wired in `MainShell` to show in-app alerts and open the corresponding reminder on tap.
- **Verification:** `flutter analyze` reports **0 errors, 0 warnings**; `flutter test` passes **16 / 16** unit and widget tests.

---

## 5. End User Aspects

- **Smooth Onboarding:** Animated splash screen transitions into a clean login/registration flow (with guest access).
- **At-a-Glance Dashboard:** Personalized time-of-day greeting, current date, location monitoring status, reminder statistics, and one-tap quick actions.
- **Effortless Reminder Management:** Create, edit, complete/restore (with Undo), and delete (with confirmation) reminders with date, time, priority, category, and custom geofence radius.
- **Interactive Map & Calendar:** Drop markers on the map to save places, view current address/coordinates, and browse or schedule reminders by date on the calendar.
- **Personalization & Privacy:** Switch between System, Light, and Dark themes, customize notification/location preferences, and keep all data local on-device.

---

## 6. Outcomes

- **Working Cross-Platform App:** Complete **RemindMeThere** application in `Source-Code/` running on Android and Web.
- **Verified Quality:** **16 / 16** automated unit and widget tests passing (`flutter test`) and **0 errors / 0 warnings** in `flutter analyze`.
- **Android Release Artifact:** Successfully built `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (`51.0 MB` / `53,425,272 bytes`).
- **Full Progression History:** Documented commit-by-commit in [CHANGELOG.md](CHANGELOG.md).
