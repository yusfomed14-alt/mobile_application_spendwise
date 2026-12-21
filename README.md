# SpendWise – Smart Daily Expense Tracker

SpendWise is a 100% offline, Material 3 Flutter expense tracker built with Clean Architecture, Provider state management, and local SQLite (`sqflite`) persistence.

## Features
- **Fast Expense Entry:** Amount-first numeric entry, today's date default, and automatic preselection of the last used category.
- **Expense Management:** Add, edit, and swipe-to-delete expenses with an **Undo** snackbar.
- **Day-Grouped Monthly Dashboard:** Navigate across months with monthly totals, month-over-month change, and budget alert banners (80% warning and 100% exceeded).
- **Custom Categories:** 8 seeded default categories (`Food`, `Transport`, `Bills`, `Shopping`, `Entertainment`, `Health`, `Education`, `Other`) plus custom categories with icon/color selection and foreign-key protection when in use.
- **Budgets & Alerts:** Overall monthly budget and per-category budgets with visual progress bars and 80%/100% alerts.
- **Statistics & Smart Insights:** Month-end spending forecast, safe daily spend, month-over-month comparison, top category, and category breakdown bars with percentages.
- **Search & Filter:** Filter across all expenses by text (title/note), category, and date range.
- **Settings & Export:** Persistent currency symbol, Light/Dark/System theme mode, and offline CSV export via the system share sheet.

## Architecture Overview
SpendWise follows a feature-first Clean Architecture (`presentation -> domain <- data`):

```text
lib/
  main.dart                 # Application entry point
  app.dart                  # MaterialApp, Material 3 teal themes, central router
  injection.dart            # Manual dependency wiring and MultiProvider setup
  core/
    constants/              # App constants and limits
    database/               # SpendWiseDatabase (SQLite schema, FK, indexes, seed) & debug seeder
    errors/                 # AppFailure hierarchy and Result<T>
    router/                 # Single central AppRouter with named route constants
    theme/                  # Light/dark Material 3 themes and icon key mapper
    utils/                  # Date helpers, money formatting, and validators
  features/
    expenses/               # domain / data / presentation
    categories/             # domain / data / presentation
    budgets/                # domain / data / presentation
    insights/               # domain (pure analytics formulas) / presentation
    settings/               # domain / data (settings + CSV export) / presentation
```

## Setup & Running

### Prerequisites
- Flutter SDK (`3.50+`, Dart `3.14+`)
- **Android:** Android SDK & an Android emulator or physical device
- **Web (Chrome / Edge):** Google Chrome and/or Microsoft Edge

### Install dependencies
```bash
flutter pub get
```

If you need to regenerate the SQLite WebAssembly/worker assets in `web/` (`sqlite3.wasm` and `sqflite_sw.js`):
```bash
dart run sqflite_common_ffi_web:setup
```

### Run on Android
List available emulators or connected Android devices, launch an emulator if needed, and run:
```bash
flutter devices
flutter emulators
flutter emulators --launch <emulator_id>
flutter run -d android
```

### Run on Google Chrome or Microsoft Edge
Use a consistent `--web-port` so browser IndexedDB storage (used by `sqflite_common_ffi_web`) persists across runs:
```bash
flutter run -d chrome --web-port 8080
```
or
```bash
flutter run -d edge --web-port 8080
```

## Running Tests & Static Checks
```bash
dart format .
flutter analyze
flutter test
```

## Building Release Binaries

### Android APK / App Bundle
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

```bash
flutter build appbundle --release
```

### Web (Chrome / Edge)
```bash
flutter build web --release
```
Output: `build/web/`
