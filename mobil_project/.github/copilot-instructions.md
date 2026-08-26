# Copilot / AI Helper Guide for mobil_project

This repo is a small Flutter application scaffolded by `flutter create`. These instructions summarize project-specific details and patterns an AI code assistant should follow to be productive immediately.

## Big picture
- **UI app**: The app entrypoint is `lib/main.dart` (widget `MainApp`) and uses `MaterialApp` + `Scaffold`.
- **Platform folders**: Native code & build files live under `android/`, `ios/`, `windows/`, `linux/`, `macos/`. Android uses Kotlin Gradle DSL (`build.gradle.kts`).
- **Generated plugin registrants**: Platform plugin registration files are under each platform's `Flutter/` or `generated_plugin_registrant.*` files—avoid editing generated files directly.

## Typical workflows & commands
- Install deps: `flutter pub get` (or `dart pub get`).
- Run app locally: `flutter run` (add `-d <device>` such as `windows`, `chrome`, `emulator-5554`).
- Build artifacts:
  - Android APK/AAB: `flutter build apk` / `flutter build appbundle` (Android builds use `android/app/build.gradle.kts`).
  - iOS: `flutter build ios` (requires macOS and Xcode).
  - Web: `flutter build web`.
- Analyze & format: `dart analyze` (or `flutter analyze`), `dart format .`.
- Tests: `flutter test` (project currently includes `flutter_test` in `pubspec.yaml` but no tests exist yet).
- Refresh native builds: when changing native code, run `flutter clean` then `flutter pub get`.

## Project-specific conventions & patterns
- Source of truth: put app code under `lib/`. Small, single-page app lives in `lib/main.dart`.
- Linting: `flutter_lints` is enabled via `pubspec.yaml`; follow default lint rules for naming, nullable safety, and widget structure.
- SDK constraint: `environment.sdk` in `pubspec.yaml` is `^3.9.2`—ensure generated code and upgrades remain compatible.
- Avoid editing generated files: do not modify files in `ios/Flutter/`, `android/.gradle/`, or platform `generated_plugin_registrant` files.

## Integration & extension points
- Add dependencies via `flutter pub add <package>`; update `pubspec.yaml` and run `flutter pub get`.
- Native platform changes:
  - Android: `android/app/` contains the app module; Gradle Kotlin DSL is used.
  - iOS: `ios/Runner/` holds native project files (e.g., `Info.plist`, `AppDelegate.swift`).
  - Desktop: `windows/runner`, `linux/runner`, `macos/Runner` contain native entry points and window code.

## Code examples & idioms
- Minimal app pattern (see `lib/main.dart`): use `StatelessWidget`/`StatefulWidget`, `MaterialApp`, `Scaffold`, and `Center` for quick UIs.
- When adding features, place widgets under `lib/` and use named constructors/keys for testability.

## When making PR suggestions
- Prefer small, focused changes that update `pubspec.yaml`, add tests under `test/`, and add docs if adding platform-specific steps.
- If suggesting native changes, include exact platform commands and indicate required host OS (e.g., `flutter build ios` requires macOS).

## Helpful files to inspect
- Entrypoint: `lib/main.dart`
- Package config: `pubspec.yaml`
- Android build: `android/app/build.gradle.kts`
- iOS runner: `ios/Runner/`
- Desktop runner examples: `windows/runner/`, `linux/runner/`, `macos/Runner/`

If anything here is unclear or you'd like more detailed guidance (CI workflows, contributor conventions, or test patterns), tell me which area to expand and I'll iterate.
