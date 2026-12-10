import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class HabitStorage {
  static const storageKey = 'habitflow.data.v1';

  Future<HabitAppData> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(storageKey);
      if (raw != null && raw.isNotEmpty) {
        return HabitAppData.fromJsonString(raw);
      }
    } catch (_) {
      // Fall back to starter state if storage is unavailable
    }
    return HabitAppData(
      name: '',
      reminders: false,
      habits: Habit.starterHabits(),
    );
  }

  Future<bool> save(HabitAppData data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(storageKey, data.toJsonString());
    } catch (_) {
      return false;
    }
  }
}
