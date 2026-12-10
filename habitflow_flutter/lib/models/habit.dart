import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HabitOption {
  final String key;
  final String label;
  final IconData icon;

  const HabitOption({
    required this.key,
    required this.label,
    required this.icon,
  });
}

const List<HabitOption> kHabitIconOptions = [
  HabitOption(key: 'book-open', label: 'Reading', icon: LucideIcons.bookOpen),
  HabitOption(key: 'book', label: 'Study', icon: LucideIcons.book),
  HabitOption(key: 'droplet', label: 'Drink water', icon: LucideIcons.droplet),
  HabitOption(key: 'activity', label: 'Exercise', icon: LucideIcons.activity),
  HabitOption(key: 'brain', label: 'Mindfulness', icon: LucideIcons.brain),
  HabitOption(key: 'moon', label: 'Sleep', icon: LucideIcons.moon),
  HabitOption(key: 'code', label: 'Coding practice', icon: LucideIcons.code),
  HabitOption(key: 'heart', label: 'Wellbeing', icon: LucideIcons.heart),
];

IconData habitIconFromKey(String? key) {
  for (final option in kHabitIconOptions) {
    if (option.key == key) return option.icon;
  }
  return LucideIcons.circle;
}

class Habit {
  final String id;
  final String title;
  final String icon;
  final String reminderTime;
  final Map<String, bool> history;

  const Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.reminderTime,
    required this.history,
  });

  Habit copyWith({
    String? id,
    String? title,
    String? icon,
    String? reminderTime,
    Map<String, bool>? history,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      icon: icon ?? this.icon,
      reminderTime: reminderTime ?? this.reminderTime,
      history: history ?? Map<String, bool>.from(this.history),
    );
  }

  bool isDoneOn(String dayKey) => history[dayKey] == true;

  int currentStreak(String todayKey) {
    int count = 0;
    DateTime cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day, 12);
    if (!isDoneOn(todayKey)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    for (int i = 0; i < 366; i++) {
      final key = formatDayKey(cursor);
      if (!isDoneOn(key)) break;
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak() {
    final completedDays = history.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList()
      ..sort();

    int best = 0;
    int run = 0;
    DateTime? previous;

    for (final key in completedDays) {
      final parts = key.split('-');
      if (parts.length != 3) continue;
      final current = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
        12,
      );
      if (previous != null && current.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = current;
    }
    return best;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'icon': icon,
        'reminderTime': reminderTime,
        'history': history,
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    final parsedHistory = <String, bool>{};
    if (rawHistory is Map) {
      rawHistory.forEach((k, v) {
        if (v == true) {
          parsedHistory[k.toString()] = true;
        }
      });
    }
    return Habit(
      id: (json['id'] ?? 'habit-${DateTime.now().millisecondsSinceEpoch}').toString(),
      title: (json['title'] ?? '').toString(),
      icon: (json['icon'] ?? 'book-open').toString(),
      reminderTime: (json['reminderTime'] ?? '').toString(),
      history: parsedHistory,
    );
  }

  static String formatDayKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String todayKey() => formatDayKey(DateTime.now());

  static String dateOffsetKey(int offsetDays) {
    final now = DateTime.now();
    final target = DateTime(now.year, now.month, now.day, 12).add(Duration(days: offsetDays));
    return formatDayKey(target);
  }

  static List<Habit> starterHabits() => [
        const Habit(
          id: 'habit-reading',
          title: 'Read for 20 minutes',
          icon: 'book-open',
          reminderTime: '20:00',
          history: {},
        ),
        const Habit(
          id: 'habit-water',
          title: 'Drink enough water',
          icon: 'droplet',
          reminderTime: '10:00',
          history: {},
        ),
        const Habit(
          id: 'habit-exercise',
          title: 'Morning exercise',
          icon: 'activity',
          reminderTime: '07:00',
          history: {},
        ),
      ];
}

class HabitAppData {
  final String name;
  final bool reminders;
  final List<Habit> habits;

  const HabitAppData({
    required this.name,
    required this.reminders,
    required this.habits,
  });

  HabitAppData copyWith({
    String? name,
    bool? reminders,
    List<Habit>? habits,
  }) {
    return HabitAppData(
      name: name ?? this.name,
      reminders: reminders ?? this.reminders,
      habits: habits ?? this.habits,
    );
  }

  int dayRate(String dayKey) {
    if (habits.isEmpty) return 0;
    final doneCount = habits.where((h) => h.isDoneOn(dayKey)).length;
    return ((doneCount / habits.length) * 100).round();
  }

  String toJsonString() => jsonEncode({
        'name': name,
        'reminders': reminders,
        'habits': habits.map((h) => h.toJson()).toList(),
      });

  factory HabitAppData.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return HabitAppData(
        name: '',
        reminders: false,
        habits: Habit.starterHabits(),
      );
    }
    final rawHabits = decoded['habits'];
    final parsedHabits = rawHabits is List
        ? rawHabits
            .whereType<Map<String, dynamic>>()
            .map((item) => Habit.fromJson(item))
            .toList()
        : Habit.starterHabits();

    return HabitAppData(
      name: (decoded['name'] ?? '').toString(),
      reminders: decoded['reminders'] == true,
      habits: parsedHabits,
    );
  }
}
