import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:habitflow/data/app_database.dart';
import 'package:habitflow/providers/app_providers.dart';
import 'package:habitflow/ui/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    Hive.init('./test_widget_hive');
    AppDatabase.users = await Hive.openBox('users_widget_test');
    AppDatabase.habits = await Hive.openBox('habits_widget_test');
    AppDatabase.logs = await Hive.openBox('logs_widget_test');
    AppDatabase.settings = await Hive.openBox('settings_widget_test');
  });

  tearDown(() async {
    await Hive.close();
    await Hive.deleteFromDisk();
  });

  testWidgets('app renders the HabitFlow splash', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
          ChangeNotifierProvider(create: (_) => AuthProvider()..load()),
          ChangeNotifierProvider(create: (_) => HabitProvider()),
        ],
        child: const HabitFlowApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(HabitFlowApp), findsOneWidget);
  });
}
