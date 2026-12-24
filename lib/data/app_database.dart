import 'package:hive_flutter/hive_flutter.dart';

class AppDatabase {
  static late Box users;
  static late Box habits;
  static late Box logs;
  static late Box settings;

  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      users = await Hive.openBox('users');
      habits = await Hive.openBox('habits');
      logs = await Hive.openBox('logs');
      settings = await Hive.openBox('settings');
    } catch (_) {
      rethrow;
    }
  }
}
