import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'add_edit_habit_screen.dart';

class HabitDetailsScreen extends StatefulWidget {
  final HabitModel habit;

  const HabitDetailsScreen({super.key, required this.habit});

  @override
  State<HabitDetailsScreen> createState() => _HabitDetailsScreenState();
}

class _HabitDetailsScreenState extends State<HabitDetailsScreen> {
  late HabitModel _currentHabit;

  @override
  void initState() {
    super.initState();
    _currentHabit = widget.habit;
  }

  void _toggleToday(bool value) {
    setState(() {
      final nextStreak = value
          ? _currentHabit.streakDays + 1
          : (_currentHabit.streakDays > 0 ? _currentHabit.streakDays - 1 : 0);
      _currentHabit = _currentHabit.copyWith(
        isCompletedToday: value,
        streakDays: nextStreak,
      );
    });
  }

  Future<void> _editHabit() async {
    final updated = await Navigator.push<HabitModel>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditHabitScreen(existingHabit: _currentHabit),
      ),
    );
    if (updated != null) {
      setState(() => _currentHabit = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habit Details & Streak'),
        actions: [
          IconButton(
            tooltip: 'Edit Habit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editHabit,
          ),
          IconButton(
            tooltip: 'Delete Habit',
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentHabit.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Category: ${_currentHabit.category}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reminder Time: ${_currentHabit.reminderTime.format(context)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Current Streak: ${_currentHabit.streakDays} consecutive days',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(title: 'Daily Completion'),
              const SizedBox(height: AppSpacing.xs),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                ),
                tileColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  side: const BorderSide(color: AppColors.border),
                ),
                title: const Text('Completed Today'),
                value: _currentHabit.isCompletedToday,
                onChanged: _toggleToday,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, _currentHabit),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: const Text('Save & Return'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
