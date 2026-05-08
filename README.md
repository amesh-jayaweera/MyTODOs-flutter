# My Todos (Flutter)

Flutter port of the **MyTODOs** Android sample (Kotlin / Jetpack Compose / Room). Same core flows: create, edit, and delete tasks; filter by status and priority; search; swipe-to-delete with undo; local persistence only (no backend).

## Requirements

- [Flutter](https://docs.flutter.dev/get-started/install) (stable channel)
- Android SDK / emulator (or a physical device) for `flutter run` on Android
- Xcode / Simulator only if you also build for iOS

## Run

```bash
cd MyTODOs-flutter
flutter pub get
flutter run
```

Debug APK:

```bash
flutter build apk --debug
# Output: build/app/outputs/flutter-apk/app-debug.apk
```

## Architecture

- **MVVM**: screens (`presentation/screens`) observe `ChangeNotifier` view models (`presentation/viewmodels`) via [provider](https://pub.dev/packages/provider).
- **Domain**: `Task`, filters, sort order, and `TaskRepository` in `lib/domain`.
- **Data**: `TaskRepositoryImpl` uses [sqflite](https://pub.dev/packages/sqflite) with SQL aligned to the original Room `TaskDao` (search, filters, sort, timestamps).

## Theming

Material 3 light/dark colors and typography mirror the Compose theme in the Android project (`Color.kt` / `Type.kt`).

## Tests / analysis

```bash
dart analyze lib test
flutter test
```

## Related project

The Kotlin reference app lives alongside this repo as **`MyTODOs`** (under the same parent directory).
