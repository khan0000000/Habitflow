import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class HistoryScreen extends StatelessWidget {
  final HabitAppData data;

  const HistoryScreen({super.key, required this.data});

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final total = data.habits.length;
    final now = DateTime.now();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        const EyebrowText('Your activity log'),
        const SizedBox(height: 6),
        const Text(
          'History',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -0.9),
        ),
        const SizedBox(height: 4),
        const Text(
          'Review how consistently you showed up.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        ...List.generate(14, (index) {
          final date = DateTime(now.year, now.month, now.day, 12).subtract(Duration(days: index));
          final dayKey = Habit.formatDayKey(date);
          final doneCount = data.habits.where((h) => h.isDoneOn(dayKey)).length;
          final pct = data.dayRate(dayKey);
          final label = index == 0
              ? 'Today'
              : index == 1
                  ? 'Yesterday'
                  : '${_months[date.month - 1]} ${date.day}';
          final weekdayLabel = _weekdays[(date.weekday - 1).clamp(0, 6)];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text(weekdayLabel, style: const TextStyle(fontSize: 9, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: LinearProgressIndicator(
                        value: (pct.clamp(0, 100)) / 100.0,
                        minHeight: 7,
                        backgroundColor: AppColors.historyTrack,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.green),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '$pct%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '$doneCount/$total',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 9, color: AppColors.muted),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
