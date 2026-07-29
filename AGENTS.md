# AGENTS.md — samhori_account_app

## Workflow
- Every fix/feature gets its own branch. Merge to `main` only after confirmed.

## Commands
- `flutter pub get` — deps
- `flutter run` — run
- `flutter test` — all tests
- `flutter test test/some_test.dart` — single file
- `flutter analyze` — lint
- `flutter build apk` — APK
- `flutter build web` — web

## Architecture
- **State:** GetX (4.7.3). All controllers eagerly instantiated via `Get.put()` in `main()` before `runApp()`. Bindings (`lib/*/bindings/`) are mostly empty pass-throughs.
- **DB:** sqflite (`samhori_accounts.db`, version 18). `getDatabasesPath()` from sqflite for path. All DB access through repositories in `lib/*/repositories/`.
- **Pattern:** Clean architecture, feature-based under `lib/<feature>/` with `controllers/`, `models/`, `repositories/`, `views/`, `bindings/`.
- **Targets:** android, ios, linux, macos, web, windows.

## Features & Routes
| Route | View | Binding |
|---|---|---|
| `/` | HomeView | — |
| `/customers` | CustomerListView | CustomerBinding |
| `/materials` | MaterialListView | MaterialBinding |
| `/sellers` | SellerListView | SellerBinding |
| `/general-costs` | GeneralCostsListView | — |
| `/monthly-stats` | MonthlyStatsView | MonthlyStatsBinding |

## Localization & Currency
- Full Arabic UI. RTL layout (`TextDirection.rtl`).
- Theme: Material 3, teal seed, `GetMaterialApp`.
- Prices in USD (`$`), stored as `REAL` in DB.

## Telegram Service
- Hardcoded bot token & 2 chat IDs in `lib/core/services/telegram_service.dart`.
- Uses `sendOrStore()` — if send fails, queues message in DB (`pending_telegram_messages`).
- `flushPendingMessages()` runs automatically on app resume via `WidgetsBindingObserver` in `SamhoriApp`.

## Testing
- `Get.testMode = true` in test setup to avoid GetX runtime issues.
- `flutter_test` SDK package.
