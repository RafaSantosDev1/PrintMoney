---
name: android-release-apk
description: >-
  Checklist and commands to safely build a production Android APK or App Bundle
  for the PrintMoney Flutter app (frontend/mobile/). Use when the user wants to
  generate, verify, or troubleshoot a release Android APK or AAB build.
---

# Android Release APK Build

Use this workflow to build a verified production Android APK (or AAB for Google Play) from `frontend/mobile/`.

## Step 1: Verify Environment

Run:

```powershell
flutter doctor -v
```

Confirm:
- Flutter SDK is healthy (`[√] Flutter`).
- Android toolchain is installed and licenses are accepted (`[√] Android toolchain`).
  - If missing, instruct the user to install Android Studio / Android SDK and run `flutter doctor --android-licenses`.

## Step 2: Pre-Build Safety Checks

Run from `frontend/mobile/`:

```powershell
flutter pub get
flutter analyze
flutter test
```

Check signing & security requirements:
- Confirm `API_BASE_URL` is a public **HTTPS** endpoint — **never** `localhost`, `127.0.0.1`, or `10.0.2.2` (`AppConfig` enforces this when `APP_ENV=production`).
- Confirm `android/key.properties` and `.jks` keystore files are **not** tracked by Git (verify with `git status`).
- Confirm no secrets or database credentials exist in `frontend/mobile/lib/`.

## Step 3: Build the Release Artifact

Run from `frontend/mobile/`:

### Release APK (direct install / testing)

```powershell
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

Output path:
`frontend/mobile/build/app/outputs/flutter-apk/app-release.apk`

### Release App Bundle (Google Play Store)

```powershell
flutter build appbundle --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.example.com/api/v1
```

Output path:
`frontend/mobile/build/app/outputs/bundle/release/app-release.aab`

## Step 4: Verify Output

1. Confirm the output `.apk` or `.aab` file exists and report its file size and path.
2. Remind the user to smoke-test the APK on a physical Android device or emulator against the staging/production API URL.
