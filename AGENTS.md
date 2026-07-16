# AGENTS.md — samhori_account_app

## Commands
- **Get dependencies:** `flutter pub get`
- **Run:** `flutter run`
- **Test all:** `flutter test`
- **Test single file:** `flutter test test/some_test.dart`
- **Lint:** `flutter analyze`
- **Build APK:** `flutter build apk`
- **Build web:** `flutter build web`

## Architecture
- **State management:** GetX (get 4.7.3)
- **Local DB:** sqflite (2.4.2+1) with path
- **Pattern:** Clean architecture, feature-based folder structure
- **Targets:** android, ios, linux, macos, web, windows

Each feature gets its own directory under `lib/<feature>/` with:
- `controllers/` — GetX controllers (business logic, state)
- `models/` — data classes, DTOs
- `repositories/` — data access (sqflite calls live here)
- `views/` — pages, widgets
- `bindings/` — GetX dependency injection bindings

## Database
- sqflite requires platform initialization before use — call `WidgetsFlutterBinding.ensureInitialized()` before opening DB.
- Use `path_provider` if you need the app documents directory for DB path (not yet installed).
- All DB operations go through repositories; controllers never touch sqflite directly.

## Routing
- Use `GetMaterialApp` instead of `MaterialApp` at root (main.dart) for GetX routing.
- Define routes via `GetPage` in GetX.

## Localization
- The full app UI is in Arabic.
- Set `locale: Locale('ar')` and `fallbackLocale: Locale('ar')` on `GetMaterialApp`.
- Use `Directionality` / `textDirection: TextDirection.rtl` for RTL layout.

## Currency
- All prices are displayed in USD (`$`).
- Price and first_payment fields are stored as `REAL` in the database.

## Testing
- Widget tests use `flutter_test` (flutter_test SDK package).
- Use `Get.testMode = true` in test setup to avoid GetX runtime issues.
