import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:habitflow/data/app_database.dart';
import 'package:habitflow/providers/app_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    Hive.init('./test_hive');
    AppDatabase.users = await Hive.openBox('users_test');
    AppDatabase.habits = await Hive.openBox('habits_test');
    AppDatabase.logs = await Hive.openBox('logs_test');
    AppDatabase.settings = await Hive.openBox('settings_test');
  });
  tearDown(() async { await Hive.close(); await Hive.deleteFromDisk(); });
  test('sign in stores a lowercase email profile and session', () async {
    final auth = AuthProvider();
    await auth.signIn('Test User', 'TEST@EXAMPLE.COM');
    expect(auth.email, 'test@example.com');
    expect(auth.profile?.name, 'Test User');
    expect(AppDatabase.settings.get('sessionEmail'), 'test@example.com');
  });
}
