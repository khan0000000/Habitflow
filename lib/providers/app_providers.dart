import 'package:flutter/material.dart';
import '../data/user_repository.dart';
import '../data/settings_repository.dart';
import '../data/habit_repository.dart';
import '../models/app_models.dart';
import '../services/notification_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsRepository _repository = SettingsRepository();
  String themeMode = 'system';
  Future<void> load() async {
    themeMode = _repository.themeMode;
    notifyListeners();
  }
  Future<void> setTheme(String value) async {
    themeMode = value;
    try { await _repository.saveThemeMode(value); } catch (_) {}
    notifyListeners();
  }
  ThemeMode get materialTheme => themeMode == 'dark' ? ThemeMode.dark : themeMode == 'light' ? ThemeMode.light : ThemeMode.system;
}

class AuthProvider extends ChangeNotifier {
  final UserRepository _users = UserRepository();
  String? email;
  UserProfile? profile;
  bool loaded = false;
  Future<void> load() async {
    try {
      email = _users.sessionEmail;
      if (email != null) { profile = _users.getByEmail(email!); }
    } catch (_) {}
    loaded = true; notifyListeners();
  }
  Future<void> signIn(String name, String inputEmail) async {
    final key = inputEmail.trim().toLowerCase();
    if (key.isEmpty || !key.contains('@')) { throw ArgumentError('Enter a valid email address.'); }
    try {
      final existing = _users.getByEmail(key);
      final user = existing ??
        UserProfile(name: name.trim().isEmpty ? key.split('@').first : name.trim(), email: key, createdAt: dayKey(DateTime.now()));
      await _users.save(user);
      await _users.setSessionEmail(key);
      email = key; profile = user;
      notifyListeners();
    } catch (_) { rethrow; }
  }
  Future<void> updateName(String name) async {
    final current = profile; if (current == null) return;
    profile = current.copyWith(name: name);
    await _users.save(profile!); notifyListeners();
  }
  Future<void> logout() async {
    try {
      for (final h in HabitRepository().all()) { await NotificationService.instance.cancel(h); }
      await _users.setSessionEmail(null);
    } catch (_) {}
    email = null; profile = null; notifyListeners();
  }
  Future<void> deleteAccount() async {
    final key = email; if (key == null) return;
    for (final habit in HabitRepository().all()) {
      await NotificationService.instance.cancel(habit);
    }
    await HabitRepository().wipeUser(key);
    try { await _users.delete(key); await _users.setSessionEmail(null); } catch (_) {}
    email = null; profile = null; notifyListeners();
  }
}

class HabitProvider extends ChangeNotifier {
  final HabitRepository _repo = HabitRepository();
  List<Habit> habits = [];
  String? _email;
  void refreshFor(String? email) {
    if (_email == email) return;
    _email = email;
    habits = email == null ? [] : _repo.all();
    if (email != null) { NotificationService.instance.rescheduleAll(habits); }
  }
  Future<void> add(String name, String emoji, List<String> times, bool reminders) async {
    final h = _repo.create(name, emoji, times, reminders);
    try { await _repo.save(h); } catch (_) { rethrow; }
    if (reminders) { await NotificationService.instance.requestPermission(); await NotificationService.instance.schedule(h); }
    habits = _repo.all(); notifyListeners();
  }
  Future<void> edit(Habit old, String name, String emoji, List<String> times, bool reminders) async {
    final updated = old.copyWith(name: name, emoji: emoji, times: times, remindersOn: reminders);
    await NotificationService.instance.cancel(old);
    await _repo.save(updated);
    await _repo.syncToday(updated);
    if (reminders) { await NotificationService.instance.requestPermission(); await NotificationService.instance.schedule(updated); }
    habits = _repo.all(); notifyListeners();
  }
  Future<void> remove(Habit h) async {
    await NotificationService.instance.cancel(h); await _repo.delete(h);
    habits = _repo.all(); notifyListeners();
  }
  HabitLog? log(String id, String date) => _repo.log(id, date);
  List<HabitLog> logsFor(String id) => _repo.logsFor(id);
  Future<void> toggle(Habit h, String date, String slot) async {
    final d = DateTime.tryParse(date); if (d == null) return;
    final now = DateTime.now();
    if (DateTime(d.year,d.month,d.day).isAfter(DateTime(now.year,now.month,now.day))) return;
    await _repo.toggle(h, date, slot); notifyListeners();
  }
  Future<String> testNotification() => NotificationService.instance.testInTenSeconds();
}
