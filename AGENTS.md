# Project Agent Rules — ActionFlow AI (`actionflow-ai-app`)

These rules apply permanently to all code, refactors, and reviews in this repository.

## 1. Architecture: Clean Architecture + MVVM
Every feature under `lib/features/<feature>/` must follow:
- `domain/`: Pure Dart entities, repository abstract interfaces, and use-cases (zero Flutter/Dio imports).
- `data/`: Remote/local datasources, JSON DTOs/mappers, and repository implementations.
- `presentation/`:
  - `viewmodels/`: Riverpod `Notifier` / `AsyncNotifier` ViewModels holding immutable `State` classes. Views must NEVER call repositories/Dio or contain business logic directly.
  - `views/` & `widgets/`: Stateless/ConsumerWidget UI bound strictly to ViewModels.

## 2. Zero Hardcoded Values
- **Strings:** All UI labels, button texts, validation messages, empty/error states, and route titles MUST live in `lib/core/constants/app_strings.dart`. Never hardcode user-visible strings inside widgets.
- **Colors:** All color tokens MUST live in `lib/core/theme/app_colors.dart` and be consumed via `Theme.of(context).colorScheme` or semantic theme extensions. Never write `Color(0xFF...)` or `Colors.*` directly inside feature screens.
- **Spacing, Radius, Typography:** Use `lib/core/theme/app_spacing.dart`, `app_radius.dart`, and `app_typography.dart`.
- **API Endpoints & Config:** All paths live in `lib/core/constants/api_endpoints.dart`; runtime URLs come from `--dart-define` in `lib/core/config/app_config.dart`.
- **Secrets:** Never embed API keys or credentials in Dart code.

## 3. Code Quality & Verification
- Separate shared reusable UI components into `lib/core/widgets/`.
- Always support mobile (`<600px`) and responsive web (`>=600px`) layouts.
- Never show fake success messages; surface real loading, empty, and error states from API responses.
- Run `flutter analyze` and `flutter test` after meaningful changes.
