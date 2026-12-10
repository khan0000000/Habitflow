import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class StatsScreen extends StatelessWidget {
  final HabitAppData data;

  const StatsScreen({super.key, required this.data});

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final today = Habit.todayKey();
    final total = data.habits.length;
    final todayRate = data.dayRate(today);
    final bestStreak = total > 0
        ? data.habits.map((h) => h.bestStreak()).reduce((a, b) => a > b ? a : b)
        : 0;

    final last7Days = List.generate(7, (i) {
      final offset = i - 6;
      final now = DateTime.now();
      final date = DateTime(now.year, now.month, now.day, 12).add(Duration(days: offset));
      final key = Habit.formatDayKey(date);
      return (
        rate: data.dayRate(key),
        label: _weekdays[(date.weekday - 1).clamp(0, 6)],
        isToday: i == 6,
      );
    });

    final average7 = (last7Days.map((e) => e.rate).reduce((a, b) => a + b) / 7).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        const EyebrowText('Your consistency'),
        const SizedBox(height: 6),
        const Text(
          'Progress overview',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -0.9),
        ),
        const SizedBox(height: 4),
        const Text(
          'A clear picture of the work you have put in.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: [
            _StatTile(label: "Today's rate", value: '$todayRate%'),
            _StatTile(label: 'Best streak', value: '$bestStreak days'),
            _StatTile(label: 'Total habits', value: '$total'),
            _StatTile(label: '7-day average', value: '$average7%'),
          ],
        ),
        const SizedBox(height: 17),
        SurfaceCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Last 7 days', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  EyebrowText('Completion rate'),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 185,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: last7Days.map((item) {
                    final fillFraction = (item.rate.clamp(0, 100)) / 100.0;
                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: 145,
                            width: 28,
                            alignment: Alignment.bottomCenter,
                            decoration: BoxDecoration(
                              color: AppColors.barTrack,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: FractionallySizedBox(
                              heightFactor: fillFraction > 0 ? fillFraction : 0.03,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: item.isToday ? AppColors.primary : AppColors.barFill,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.label,
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }
}
