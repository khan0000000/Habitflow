# Project Rules — HabitFlow (CS-314 Lab 12)

## Read First
- Project proposal: HabitFlow (Daily Habit Tracker Mobile Application)
- Scope for Lab 12: UI Development Part I with local sample data only

## Code & Architecture Rules
- Flutter & Dart with clean, readable folders (`theme`, `models`, `data`, `widgets`, `screens`).
- Centralize colors, spacing, border radius, and text styles in `lib/theme/app_theme.dart`.
- Keep UI screens decoupled from backend/database/notification implementations during Lab 12.
- Never use `print` statements in production Dart code.
- Never hardcode API keys, secrets, or tokens in source files or Git.

## Workflow Rules
- Work on one screen or widget at a time.
- List every file created or modified.
- Check for layout overflow, scrolling, and back-navigation safety before finishing a screen.
- Run `flutter analyze` before marking a step complete.
