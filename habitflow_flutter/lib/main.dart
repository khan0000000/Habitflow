import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'models/habit.dart';
import 'screens/habits_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/stats_screen.dart';
import 'services/habit_storage.dart';
import 'theme/app_theme.dart';
import 'widgets/common_widgets.dart';
import 'widgets/habit_modal_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HabitFlowApp());
}

class HabitFlowApp extends StatelessWidget {
  const HabitFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HabitFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      home: const HabitFlowShell(),
    );
  }
}

class HabitFlowShell extends StatefulWidget {
  const HabitFlowShell({super.key});

  @override
  State<HabitFlowShell> createState() => _HabitFlowShellState();
}

class _HabitFlowShellState extends State<HabitFlowShell> {
  final HabitStorage _storage = HabitStorage();
  HabitAppData _data = HabitAppData(
    name: '',
    reminders: false,
    habits: Habit.starterHabits(),
  );
  bool _loadingSplash = true;
  int _currentTab = 0;

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final loaded = await _storage.load();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      _data = loaded;
      _loadingSplash = false;
    });
  }

  Future<void> _persist(HabitAppData next, {String? toastMessage}) async {
    setState(() => _data = next);
    final saved = await _storage.save(next);
    if (!mounted) return;
    if (!saved) {
      showAppToast(context, 'Could not save data on this device');
    } else if (toastMessage != null) {
      showAppToast(context, toastMessage);
    }
  }

  void _toggleHabit(String habitId) {
    final today = Habit.todayKey();
    final updated = _data.habits.map((h) {
      if (h.id != habitId) return h;
      final nextHistory = Map<String, bool>.from(h.history);
      if (nextHistory[today] == true) {
        nextHistory.remove(today);
      } else {
        nextHistory[today] = true;
      }
      return h.copyWith(history: nextHistory);
    }).toList();
    _persist(_data.copyWith(habits: updated));
  }

  void _openHabitModal({Habit? existing}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => HabitModalSheet(
        initialHabit: existing,
        onSave: (savedHabit) {
          final exists = _data.habits.any((h) => h.id == savedHabit.id);
          final nextHabits = exists
              ? _data.habits.map((h) => h.id == savedHabit.id ? savedHabit : h).toList()
              : [..._data.habits, savedHabit];
          _persist(
            _data.copyWith(habits: nextHabits),
            toastMessage: exists ? 'Habit updated' : 'Habit added',
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteHabit(Habit habit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        title: const Text('Delete habit?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        content: Text(
          'Delete “${habit.title}” and its saved completion history?',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.muted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redSoft,
              foregroundColor: AppColors.red,
              elevation: 0,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      final nextHabits = _data.habits.where((h) => h.id != habit.id).toList();
      _persist(_data.copyWith(habits: nextHabits), toastMessage: 'Habit deleted');
    }
  }

  String _formattedToday() {
    final now = DateTime.now();
    final wk = _weekdays[(now.weekday - 1).clamp(0, 6)];
    final mo = _months[(now.month - 1).clamp(0, 11)];
    return '$wk, $mo ${now.day}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingSplash) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(
          child: Container(
            width: 340,
            padding: const EdgeInsets.symmetric(horizontal: 29, vertical: 37),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(LucideIcons.checkCheck, color: Colors.white, size: 30),
                ),
                const SizedBox(height: 18),
                const Text(
                  'HabitFlow',
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -0.7),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Build better habits, one day at a time.',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                const SizedBox(height: 22),
                const SizedBox(
                  width: 145,
                  child: LinearProgressIndicator(
                    minHeight: 4,
                    color: AppColors.primary,
                    backgroundColor: Color(0xFFEFEFF6),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_data.name.trim().isEmpty) {
      return OnboardingScreen(
        onContinue: (name) {
          _persist(_data.copyWith(name: name));
        },
      );
    }

    final initial = _data.name.trim().substring(0, 1).toUpperCase();

    final pages = [
      HomeScreen(
        data: _data,
        onToggleHabit: _toggleHabit,
        onManageHabitsTap: () => setState(() => _currentTab = 1),
      ),
      HabitsScreen(
        habits: _data.habits,
        onAddTap: () => _openHabitModal(),
        onEditTap: (habit) => _openHabitModal(existing: habit),
        onDeleteTap: _confirmDeleteHabit,
      ),
      StatsScreen(data: _data),
      HistoryScreen(data: _data),
      SettingsScreen(
        currentName: _data.name,
        remindersEnabled: _data.reminders,
        onSaveName: (name) {
          _persist(_data.copyWith(name: name), toastMessage: 'Name saved on this device');
        },
        onToggleReminders: (enabled) {
          _persist(_data.copyWith(reminders: enabled), toastMessage: 'Reminder preference saved');
        },
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(LucideIcons.checkCheck, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 11),
                      const Text(
                        'HabitFlow',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        _formattedToday(),
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 39,
                        height: 39,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFE9E7FF),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _currentTab,
                children: pages,
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: NavigationBar(
          selectedIndex: _currentTab,
          onDestinationSelected: (index) => setState(() => _currentTab = index),
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.soft,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(LucideIcons.house, size: 18),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.listChecks, size: 18),
              label: 'Habits',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.chartNoAxesColumnIncreasing, size: 18),
              label: 'Stats',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.history, size: 18),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(LucideIcons.settings2, size: 18),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
