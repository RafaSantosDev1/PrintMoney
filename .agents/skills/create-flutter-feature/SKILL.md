---
name: create-flutter-feature
description: >-
  Step-by-step workflow to scaffold and test a new feature in the PrintMoney
  Flutter app (frontend/mobile/) following the project's layered architecture
  (core, data, features, shared). Use when the user asks to add a new screen,
  module, or REST-backed feature in Flutter.
---

# Create Flutter Feature

Follow this procedure whenever adding a new feature `<feature>` to `frontend/mobile/`.

## Prerequisites

1. Confirm the feature scope and the backend REST contract in `docs/api/`.
2. Inspect `frontend/mobile/lib/features/home/` as the reference implementation.

## Step 1: Data Layer (`lib/data/`)

Create only the files needed for this feature:

1. **Model** — `frontend/mobile/lib/data/models/<entity>.dart`
   - Immutable Dart class with `const` constructor, `fromJson(Map<String, dynamic>)`, and `toJson()` (when sending payloads).
   - Unwrap the standard backend `{ "success": true, "data": ... }` envelope consistently.
2. **API Service** — `frontend/mobile/lib/data/services/<feature>_api_service.dart`
   - Inject `ApiClient` (`lib/core/network/api_client.dart`).
   - Add endpoint path constants to `lib/core/constants/api_constants.dart`.
3. **Repository** — `frontend/mobile/lib/data/repositories/<feature>_repository.dart`
   - Define an `abstract interface class <Feature>Repository`.
   - Implement `Remote<Feature>Repository` delegating to `<Feature>ApiService`.

## Step 2: Feature Layer (`lib/features/<feature>/`)

1. **Controller** — `controllers/<feature>_controller.dart`
   - Extend `ChangeNotifier`.
   - Depend only on `<Feature>Repository` (never on `ApiClient` directly).
   - Expose clear loading, data, and error states; catch `ApiException` for user-friendly error messages.
2. **Widgets** — `widgets/<widget_name>.dart`
   - Small, stateless Material Design 3 components receiving data and callbacks via constructor parameters.
3. **Screen** — `screens/<feature>_screen.dart`
   - Use `AppScaffold` (`lib/shared/widgets/app_scaffold.dart`) and `ListenableBuilder` bound to the controller.

## Step 3: Wiring & Navigation

- Wire dependencies cleanly in `frontend/mobile/lib/main.dart` (or the app router once introduced).
- Ensure controllers and owned resources are disposed in `State.dispose()`.

## Step 4: Tests

1. **Unit tests** — `frontend/mobile/test/unit/<feature>_repository_test.dart`
   - Use `MockClient` (`package:http/testing.dart`) to test JSON parsing and HTTP error mapping.
2. **Widget test** — `frontend/mobile/test/<feature>_screen_test.dart`
   - Inject a fake `<Feature>Repository` to verify initial state, loading/success rendering, and error display.

## Step 5: Verify

Run from `frontend/mobile/`:

```powershell
flutter analyze
flutter test
```

Both commands must complete with zero errors and all tests passing.
