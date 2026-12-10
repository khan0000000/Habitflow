import 'package:flutter/material.dart';
import '../data/sample_habit_data.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';
import '../widgets/habit_card.dart';
import '../widgets/section_header.dart';
import 'add_edit_habit_screen.dart';
import 'habit_details_screen.dart';
import 'progress_stats_screen.dart';
import 'reminder_settings_screen.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key});

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  final List<HabitModel> _habits = List<HabitModel>.from(sampleHabits);

  void _toggleCompletion(String id) {
    setState(() {
      final index = _habits.indexWhere((item) => item.id == id);
      if (index == -1) return;

      final current = _habits[index];
      final nextCompleted = !current.isCompletedToday;
      final nextStreak = nextCompleted
          ? current.streakDays + 1
          : (current.streakDays > 0 ? current.streakDays - 1 : 0);

      _habits[index] = current.copyWith(
        isCompletedToday: nextCompleted,
        streakDays: nextStreak,
      );
    });
  }

  Future<void> _openAddHabit() async {
    final HabitModel? created = await Navigator.push<HabitModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditHabitScreen()),
    );

    if (created != null) {
      setState(() {
        _habits.insert(0, created);
      });
    }
  }

  Future<void> _openHabitDetails(HabitModel habit) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(builder: (_) => HabitDetailsScreen(habit: habit)),
    );

    if (result == 'delete') {
      setState(() {
        _habits.removeWhere((item) => item.id == habit.id);
      });
    } else if (result is HabitModel) {
      setState(() {
        final idx = _habits.indexWhere((item) => item.id == result.id);
        if (idx != -1) _habits[idx] = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final completed = _habits.where((h) => h.isCompletedToday).length;
    final total = _habits.length;
    final ratio = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HabitFlow'),
        actions: [
          IconButton(
            tooltip: 'Progress & Statistics',
            icon: const Icon(Icons.bar_chart_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProgressStatsScreen(habits: _habits),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Reminder Settings',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ReminderSettingsScreen(),
                ),
              );
            },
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
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Habit Progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$completed of $total habits completed today',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'My Daily Habits',
                actionLabel: '$total habits',
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: _habits.isEmpty
                    ? Center(
                        child: Text(
                          'No habits in list. Tap "+ Add Habit" to create one.',
                          style: Theme.of(context).textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        itemCount: _habits.length,
                        itemBuilder: (context, index) {
                          final item = _habits[index];
                          return HabitCard(
                            habit: item,
                            onToggleComplete: () => _toggleCompletion(item.id),
                            onTap: () => _openHabitDetails(item),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddHabit,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }
}
