# Frontend Rules — PrintMoney Flutter Mobile App

These rules are always active when working inside `frontend/mobile/`.

## Architecture Boundaries

- Keep the Flutter app strictly decoupled from the backend and database.
- Never connect directly to PostgreSQL or store database credentials in Flutter.
- All backend communication must go through `lib/core/network/api_client.dart` using JSON over REST.
- Respect the layered folder structure:
  - `lib/core/` — app configuration, constants, typed errors, HTTP client, shared utilities.
  - `lib/data/` — DTOs/models (`models/`), low-level API callers (`services/`), and repository abstractions + implementations (`repositories/`).
  - `lib/features/<feature>/` — feature-scoped `screens/`, `widgets/`, and `controllers/`.
  - `lib/shared/` — reusable UI components (`widgets/`) and Material Design 3 theming (`themes/`).

## UI & Code Conventions

- Use **Material Design 3** via `package:material_ui/material_ui.dart` and the centralized `AppTheme` (`lib/shared/themes/app_theme.dart`).
- Keep `screens/` focused on layout and state binding; put state management and API orchestration in `controllers/`.
- Keep `widgets/` small, composable, and free of direct HTTP calls.
- Avoid premature abstractions and third-party dependencies unless clearly justified.
- Keep all code, comments, and tests cleanly typed and free of `dart:io` imports in cross-platform code (Web compatibility).

## Configuration & Security

- Configure the API base URL exclusively via `AppConfig` and `--dart-define=API_BASE_URL=...`.
- Never hardcode secrets, tokens, or production credentials in Dart source files.
- Never allow `localhost`, `127.0.0.1`, or `10.0.2.2` in production (`APP_ENV=production`) builds.

## Verification

Before finishing any Flutter change, run from `frontend/mobile/`:

```powershell
flutter analyze
flutter test
```
