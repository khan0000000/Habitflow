import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/models/app_models.dart';

void main() {
  test('habit map round trip retains configured reminder times', () {
    const habit = Habit(id:'h1', userEmail:'u@example.com', name:'Exercise', emoji:'E',
      times:['06:00','18:00'], remindersOn:true, createdAt:'2026-12-01');
    final restored = Habit.fromMap(habit.toMap());
    expect(restored.name, 'Exercise');
    expect(restored.times, ['06:00','18:00']);
    expect(restored.remindersOn, isTrue);
  });
}
