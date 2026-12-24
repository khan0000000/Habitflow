import 'package:uuid/uuid.dart';
import 'app_database.dart';
import '../models/app_models.dart';

class HabitRepository {
  String get _email => AppDatabase.settings.get('sessionEmail') as String? ?? '';
  List<Habit> all() {
    try {
      return AppDatabase.habits.values
        .map((v) => Habit.fromMap(Map<String, dynamic>.from(v as Map)))
        .where((h) => h.userEmail == _email).toList();
    } catch (_) { return []; }
  }
  Future<void> save(Habit h) async {
    try { await AppDatabase.habits.put(h.id, h.toMap()); } catch (_) { rethrow; }
  }
  Future<void> delete(Habit h) async {
    try {
      await AppDatabase.habits.delete(h.id);
      final keys = AppDatabase.logs.keys.where((k) => k.toString().startsWith('${h.id}|')).toList();
      for (final k in keys) { await AppDatabase.logs.delete(k); }
    } catch (_) { rethrow; }
  }
  Habit create(String name, String emoji, List<String> times, bool reminders) => Habit(
    id: const Uuid().v4(), userEmail: _email, name: name, emoji: emoji,
    times: times, remindersOn: reminders, createdAt: dayKey(DateTime.now()));
  List<HabitLog> logsFor(String id) {
    try {
      return AppDatabase.logs.values
        .map((v) => HabitLog.fromMap(Map<String, dynamic>.from(v as Map)))
        .where((log) => log.habitId == id).toList();
    } catch (_) { return []; }
  }
  HabitLog? log(String id, String date) {
    try {
      final raw = AppDatabase.logs.get('$id|$date');
      return raw == null ? null : HabitLog.fromMap(Map<String, dynamic>.from(raw as Map));
    } catch (_) { return null; }
  }
  Future<void> toggle(Habit h, String date, String slot) async {
    try {
      final old = log(h.id, date);
      final done = old == null ? <String>[] : List<String>.from(old.done);
      if (done.contains(slot)) { done.remove(slot); } else { done.add(slot); }
      await AppDatabase.logs.put('${h.id}|$date',
        HabitLog(habitId: h.id, date: date, done: done, total: old?.total ?? h.slots.length).toMap());
    } catch (_) { rethrow; }
  }
  Future<void> syncToday(Habit h) async {
    final today = dayKey(DateTime.now());
    final old = log(h.id, today);
    if (old == null) return;
    await AppDatabase.logs.put('${h.id}|$today', HabitLog(habitId: h.id, date: today,
        done: old.done.where(h.slots.contains).toList(), total: h.slots.length).toMap());
  }
  Future<void> wipeUser(String email) async {
    try {
      final ids = all().where((h) => h.userEmail == email).map((h) => h.id).toSet();
      for (final id in ids) { await AppDatabase.habits.delete(id); }
      final keys = AppDatabase.logs.keys.where((k) => ids.any((id) => k.toString().startsWith('$id|'))).toList();
      for (final k in keys) { await AppDatabase.logs.delete(k); }
    } catch (_) { rethrow; }
  }
}
