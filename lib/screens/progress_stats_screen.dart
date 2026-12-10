import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class ProgressStatsScreen extends StatelessWidget {
  final List<HabitModel> habits;

  const ProgressStatsScreen({super.key, required this.habits});

  @override
  Widget build(BuildContext context) {
    final completedToday = habits.where((h) => h.isCompletedToday).length;
    final topStreak = habits.isEmpty
        ? 0
        : habits.map((h) => h.streakDays).reduce((a, b) => a > b ? a : b);

    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sampleCompletion = [0.75, 1.0, 0.5, 0.75, 0.75, 0.5, 1.0];

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & Statistics')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Completed Today',
                      value: '$completedToday/${habits.length}',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _MetricCard(
                      title: 'Top Streak',
                      value: '$topStreak days',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'Weekly Consistency (Sample)',
                actionLabel: '7 Days',
              ),
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(days.length, (index) {
                    final rate = sampleCompletion[index];
                    return Column(
                      children: [
                        Container(
                          width: 24,
                          height: 92,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Container(
                            width: 24,
                            height: 92 * rate,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[index],
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;

  const _MetricCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.headlineMedium),
        ],
      ),
    );
  }
}
