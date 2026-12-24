import 'app_database.dart';
import '../models/app_models.dart';

class UserRepository {
  String? get sessionEmail {
    try { return AppDatabase.settings.get('sessionEmail') as String?; } catch (_) { return null; }
  }
  Future<void> setSessionEmail(String? email) async {
    try { await AppDatabase.settings.put('sessionEmail', email); } catch (_) { rethrow; }
  }
  UserProfile? getByEmail(String email) {
    try {
      final raw = AppDatabase.users.get(email.toLowerCase());
      return raw == null ? null : UserProfile.fromMap(Map<String, dynamic>.from(raw as Map));
    } catch (_) { return null; }
  }
  Future<void> save(UserProfile profile) async {
    try { await AppDatabase.users.put(profile.email.toLowerCase(), profile.toMap()); } catch (_) { rethrow; }
  }
  Future<void> delete(String email) async {
    try { await AppDatabase.users.delete(email.toLowerCase()); } catch (_) { rethrow; }
  }
}
