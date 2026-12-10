# CS-314 Mobile Application Development — Lab Task 12 Submission
**Project:** HabitFlow — Build Better Habits, One Day at a Time.  
**Course:** CS-314 (5th Semester, Department of Computer Science, UET Peshawar)  
**Instructor:** Moeen Ahmad  

---

## 1. Group Members & Contributions
1. **M.Sudais Qureshi (24PWBCS1294):** Project setup, `AppTheme`, `WelcomeScreen`, and `HomeDashboardScreen` layout & progress bar.
2. **Haseeb Imran (24PWBCS1347):** `HabitModel`, `sample_habit_data.dart`, reusable `HabitCard` & `SectionHeader` widgets, and `HabitDetailsScreen`.
3. **Behroz Khan (24PWBCS1341):** `AddEditHabitScreen` (form, category chips, time picker), `ProgressStatsScreen`, `ReminderSettingsScreen`, and `Navigator` flow testing.

---

## 2. Implemented Screens (6 Screens)
1. **WelcomeScreen (`lib/screens/welcome_screen.dart`):** Opening screen introducing HabitFlow and navigating to `HomeDashboardScreen`.
2. **HomeDashboardScreen (`lib/screens/home_dashboard_screen.dart`):** Displays today's habit completion progress, sample habit cards, completion toggles, and navigation buttons.
3. **AddEditHabitScreen (`lib/screens/add_edit_habit_screen.dart`):** Form screen with title validation, category chips (`Reading`, `Exercise`, `Study`, `Health`), and reminder time picker.
4. **HabitDetailsScreen (`lib/screens/habit_details_screen.dart`):** Shows habit details, streak count, daily check-in switch, edit action, and delete action.
5. **ProgressStatsScreen (`lib/screens/progress_stats_screen.dart`):** Shows completed today count, top streak, and a 7-day consistency bar chart using sample data.
6. **ReminderSettingsScreen (`lib/screens/reminder_settings_screen.dart`):** Notification toggle UI for daily reminders, sound, and vibration.

---

## 3. Remaining UI Work for Lab 13 (UI Development Part II)
1. **Login / Registration Screen (or Guest Mode UI):** Optional account screen if authentication is included in the final app.
2. **Habit History Screen:** View past days' habit completion records using sample/local data.
3. **Category Filter & Layout Polish:** Filter habits on the dashboard by category and verify zero layout overflow across screen sizes before Week 14 data/notification integration.
