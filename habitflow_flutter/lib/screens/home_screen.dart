import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatelessWidget {
  final HabitAppData data;
  final ValueChanged<String> onToggleHabit;
  final VoidCallback onManageHabitsTap;

  const HomeScreen({
    super.key,
    required this.data,
    required this.onToggleHabit,
    required this.onManageHabitsTap,
  });

  @override
  Widget build(BuildContext context) {
    final today = Habit.todayKey();
    final total = data.habits.length;
    final done = data.habits.where((h) => h.isDoneOn(today)).length;
    final rate = total > 0 ? ((done / total) * 100).round() : 0;
    final bestCurrentStreak = total > 0
        ? data.habits.map((h) => h.currentStreak(today)).reduce((a, b) => a > b ? a : b)
        : 0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        _WelcomeBanner(
          name: data.name,
          rate: rate,
          done: done,
          total: total,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: SurfaceCard(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(LucideIcons.flame, size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      '$bestCurrentStreak',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                    const Text('Current streak', style: TextStyle(fontSize: 10, color: AppColors.muted)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SurfaceCard(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(LucideIcons.target, size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(height: 13),
                    Text(
                      '$total',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                    const Text('Active habits', style: TextStyle(fontSize: 10, color: AppColors.muted)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's habits",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            TextButton.icon(
              onPressed: onManageHabitsTap,
              icon: const Text(
                'Manage habits',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
              label: const Icon(LucideIcons.arrowUpRight, size: 13, color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (data.habits.isEmpty)
          const EmptyStateBox(
            icon: LucideIcons.clipboardList,
            message: 'No habits yet. Add your first habit to get started.',
          )
        else
          ...data.habits.map((habit) {
            final isDone = habit.isDoneOn(today);
            final streak = habit.currentStreak(today);
            final subtitle = isDone
                ? 'Completed today · $streak day streak'
                : habit.reminderTime.isNotEmpty
                    ? 'Reminder at ${habit.reminderTime} · $streak day streak'
                    : 'Daily habit · $streak day streak';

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
                    Container(
                      width: 41,
                      height: 41,
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(habitIconFromKey(habit.icon), color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => onToggleHabit(habit.id),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: isDone ? AppColors.green : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isDone ? AppColors.green : const Color(0xFFD8DCE7),
                            width: 1.5,
                          ),
                        ),
                        child: isDone
                            ? const Icon(LucideIcons.check, size: 16, color: Colors.white)
                            : null,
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

class _WelcomeBanner extends StatelessWidget {
  final String name;
  final int rate;
  final int done;
  final int total;

  const _WelcomeBanner({
    required this.name,
    required this.rate,
    required this.done,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = name.trim().isEmpty ? 'there' : name.trim();
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.welcomeCard,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const EyebrowText('Your daily space', color: AppColors.welcomeEyebrow),
          const SizedBox(height: 10),
          Text(
            'Welcome back, $displayName!',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Small steps today create meaningful change tomorrow.',
            style: TextStyle(fontSize: 12, color: AppColors.welcomeSub),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 76,
                      height: 76,
                      child: CircularProgressIndicator(
                        value: (rate.clamp(0, 100)) / 100.0,
                        strokeWidth: 6,
                        backgroundColor: AppColors.ringTrack,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.ringAccent),
                      ),
                    ),
                    Text(
                      '$rate%',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 17),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$done of $total habits completed',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      "Today's progress",
                      style: TextStyle(fontSize: 11, color: AppColors.welcomeSub),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
