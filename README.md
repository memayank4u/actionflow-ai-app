# ActionFlow AI — Flutter App (Android, iOS & Web)

Cross-platform Clean Architecture + MVVM Flutter client for **ActionFlow AI** (*From everyday information to completed actions*).

## Architecture
- **Pattern:** Feature-first Clean Architecture + MVVM (`domain` -> `data` -> `presentation/viewmodels` -> `presentation/views`)
- **State Management:** Riverpod 3.x (`Notifier`)
- **Navigation:** `GoRouter` with auth guards & responsive shell (`NavigationBar` mobile / `NavigationRail` web)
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
dart analyze
flutter test
```

## Free Cloudflare Web Deployment
```bash
flutter build web --release --dart-define=API_BASE_URL=https://your-api-url.example.com
npx wrangler deploy
```
Uses `wrangler.toml` with Cloudflare Workers Static Assets and `single-page-application` routing fallback (`$0/month`).
