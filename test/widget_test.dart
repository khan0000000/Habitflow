import 'package:flutter_test/flutter_test.dart';

import 'package:habitflow/main.dart';

void main() {
  testWidgets('welcome screen opens the habit dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitFlowApp());

    expect(find.text('Start Tracking Habits'), findsOneWidget);

    await tester.tap(find.text('Start Tracking Habits'));
    await tester.pumpAndSettle();

    expect(find.text('Today\'s Habit Progress'), findsOneWidget);
  });
}
