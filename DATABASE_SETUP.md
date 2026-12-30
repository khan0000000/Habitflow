# HabitFlow local database setup (Hive)

HabitFlow uses Hive as an embedded on-device database. There is no Firebase, MySQL, MongoDB, or remote server URL to enter. The application creates and opens its four Hive boxes automatically at startup.

## 1. Install packages
Open the extracted `habitflow` folder in VS Code and run:

```powershell
flutter pub get
```

## 2. Initialize Hive
This is already implemented in `lib/main.dart` and `lib/data/app_database.dart`:

```dart
WidgetsFlutterBinding.ensureInitialized();
await AppDatabase.init();
```

`AppDatabase.init()` calls `Hive.initFlutter()` and opens `users`, `habits`, `logs`, and `settings`. Do not open boxes from screens or widgets.

## 3. Understand where data is saved
- `users`: lowercase email key, with name, email and created date.
- `habits`: UUID v4 key, with owner email, title, selected times, reminder setting and created date.
- `logs`: `habitId|yyyy-MM-dd` key, with completed slots and the original total slot count.
- `settings`: current session email and theme mode.

The repositories in `lib/data/` are the only application layer that reads or writes Hive. Providers call repositories; screens call providers.

## 4. Test the database connection
1. Run `flutter run` on your Android phone or emulator.
2. Enter a name and an email address on the first screen.
3. Open **My Habits**, add a habit and choose one or more reminder times.
4. Return to Home and mark one time as complete.
5. Close and reopen HabitFlow. The profile, habit and check-in should still be there.
6. Log out, enter a different email and confirm the other profile does not see the first profile's habits.
7. Log back into the original email and confirm its data remains.

## 5. Run automated checks

```powershell
flutter test
flutter analyze
```

Hive is local-only. If you later need the same data synchronized between multiple phones, that is a separate cloud-backend feature and would require authentication, API/security rules and a migration plan. It is not part of this local-storage specification.
