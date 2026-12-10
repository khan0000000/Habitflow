import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class HabitsScreen extends StatelessWidget {
  final List<Habit> habits;
  final VoidCallback onAddTap;
  final ValueChanged<Habit> onEditTap;
  final ValueChanged<Habit> onDeleteTap;

  const HabitsScreen({
    super.key,
    required this.habits,
    required this.onAddTap,
    required this.onEditTap,
    required this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final today = Habit.todayKey();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EyebrowText('Your routines'),
                  SizedBox(height: 6),
                  Text(
                    'My Habits',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.9,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Keep your daily commitments moving.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            PrimaryButton(
              label: 'Add habit',
              icon: LucideIcons.plus,
              onPressed: onAddTap,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (habits.isEmpty)
          const EmptyStateBox(
            icon: LucideIcons.listChecks,
            message: 'No habits created yet. Add a habit to begin.',
          )
        else
          ...habits.map((habit) {
            final streak = habit.currentStreak(today);
            final reminderLabel = habit.reminderTime.isNotEmpty
                ? 'Reminder ${habit.reminderTime}'
                : 'No reminder set';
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
                            '$streak day streak · $reminderLabel',
                            style: const TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => onEditTap(habit),
                      icon: const Icon(LucideIcons.pencil, size: 15, color: AppColors.muted),
                      tooltip: 'Edit habit',
                    ),
                    IconButton(
                      onPressed: () => onDeleteTap(habit),
                      icon: const Icon(LucideIcons.trash2, size: 15, color: AppColors.muted),
                      tooltip: 'Delete habit',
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
