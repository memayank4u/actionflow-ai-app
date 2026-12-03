# ActionFlow AI — Flutter App (Android & Web Verified; iOS Target Ready)

Cross-platform Clean Architecture + MVVM Flutter client for **ActionFlow AI** (*Turn messy notes into structured, human-approved actions*).

## Platform Support
- **Web (Flutter Web):** Verified live in browser and deployed on Cloudflare Workers (`https://actionflow-ai-web.memayank4u.workers.dev/`).
- **Android Mobile:** Verified live on physical Android 13 hardware (`vivo 2018`) with adaptive launcher icon and Material 3 bottom sheets.
- **iOS:** Platform target & app icon assets configured; **not yet tested on physical iOS hardware or simulator**.

## Architecture
- **Pattern:** Feature-first Clean Architecture + MVVM (`domain` -> `data` -> `presentation/viewmodels` -> `presentation/views`)
- **State Management:** Riverpod 3.x (`Notifier`)
- **Navigation:** `GoRouter` with public Web landing preview (`/`) & auth guards (`/dashboard`, `/inbox`, `/approvals`, `/tasks`, `/activity`)
- **Modern UX:** Material 3 tonal surfaces (light & dark), animated shimmer skeletons, adaptive BottomSheets/Dialogs, and optimistic state updates with rollback
- **Centralized Tokens:** `AppStrings`, `AppColors`, `AppSpacing`, `ApiEndpoints`, `AppConfig`

## Local Run

### 1. Flutter Web (Chrome)
```bash
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

### 2. Android Mobile (Vivo / USB Device via ADB Reverse)
```bash
adb reverse tcp:8000 tcp:8000
flutter run -d <device_id> --dart-define=API_BASE_URL=http://localhost:8000
```

## Testing
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```
Runs **8 Flutter test cases** (`6` widget tests + `2` ViewModel unit tests) covering auth validation, Smart Inbox extraction & error handling, responsive NavigationBar/NavigationRail, shimmer skeletons, adaptive overlays, optimistic rollback, and LandingView.

## Android APK Downloads (GitHub Releases)
Every push to `main` automatically builds and publishes public Android APK binaries (no GitHub sign-in required):

- **Release APK (Recommended for Android Devices):** https://github.com/memayank4u/actionflow-ai-app/releases/latest/download/actionflow-ai-release.apk
- **Profile APK (Flutter Performance Telemetry Build):** https://github.com/memayank4u/actionflow-ai-app/releases/latest/download/actionflow-ai-profile.apk
- **All Releases:** https://github.com/memayank4u/actionflow-ai-app/releases/latest

> Tap **Back to Overview** on the Sign In screen inside the APK to explore the interactive Smart Inbox preview offline even without running a local backend.

## Free Cloudflare Web Deployment
```bash
flutter build web --release --dart-define=API_BASE_URL=https://your-api-url.example.com
npx wrangler deploy
```
Uses `wrangler.toml` with Cloudflare Workers Static Assets and `single-page-application` routing fallback (`$0/month`).

## Screenshots

### Web Overview & Approval Center (`1280×800`)
| Landing Overview & Interactive Preview | Human-in-the-Loop Approval Center |
| :---: | :---: |
| ![ActionFlow AI Web Landing](docs/screenshots/landing_web.png) | ![ActionFlow AI Web Approval Center](docs/screenshots/approvals_web.png) |

### Android Smart Inbox & Synced Tasks (`1080×2400`)
| Smart Inbox AI Extraction | Synced Tasks After Approval |
| :---: | :---: |
| <img src="docs/screenshots/inbox_android.png" width="320" alt="ActionFlow AI Android Smart Inbox"/> | <img src="docs/screenshots/tasks_android.png" width="320" alt="ActionFlow AI Android Tasks"/> |
