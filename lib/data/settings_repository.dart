import 'app_database.dart';

class SettingsRepository {
  String get themeMode {
    try { return AppDatabase.settings.get('themeMode') as String? ?? 'system'; } catch (_) { return 'system'; }
  }
  Future<void> saveThemeMode(String value) async {
    try { await AppDatabase.settings.put('themeMode', value); } catch (_) { rethrow; }
  }
}
