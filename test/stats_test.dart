import 'package:flutter_test/flutter_test.dart';
import 'package:habitflow/models/app_models.dart';

void main() {
  test('date keys are zero padded and calendar-safe', () {
    expect(dayKey(DateTime(2026, 2, 3)), '2026-02-03');
    expect(dayKey(DateTime(2026, 3, 0)), '2026-02-28');
  });
  test('habit slots fall back to day', () {
    const h = Habit(id:'1', userEmail:'a@b.c', name:'Read', emoji:'R', times:[], remindersOn:false, createdAt:'2026-01-01');
    expect(h.slots, ['day']);
  });
  test('streak starts from yesterday when today is incomplete', () {
    const habit = Habit(id:'h', userEmail:'a@b.c', name:'Read', emoji:'R', times:['08:00'], remindersOn:false, createdAt:'2026-12-01');
    final logs = [
      const HabitLog(habitId:'h', date:'2026-12-19', done:['08:00'], total:1),
      const HabitLog(habitId:'h', date:'2026-12-20', done:['08:00'], total:1),
      const HabitLog(habitId:'h', date:'2026-12-21', done:[], total:1),
    ];
    expect(currentStreakFor(habit, logs, DateTime(2026,12,21)), 2);
  });
  test('log preserves original total', () {
    const log = HabitLog(habitId:'h', date:'2026-01-01', done:['08:00'], total:2);
    expect(HabitLog.fromMap(log.toMap()).total, 2);
  });
}
