import 'package:flutter/material.dart';

class HabitModel {
  final String id;
  final String title;
  final String category;
  final TimeOfDay reminderTime;
  final int streakDays;
  final bool isCompletedToday;

  const HabitModel({
    required this.id,
    required this.title,
    required this.category,
    required this.reminderTime,
    required this.streakDays,
    required this.isCompletedToday,
  });

  HabitModel copyWith({
    String? id,
    String? title,
    String? category,
    TimeOfDay? reminderTime,
    int? streakDays,
    bool? isCompletedToday,
  }) {
    return HabitModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      reminderTime: reminderTime ?? this.reminderTime,
      streakDays: streakDays ?? this.streakDays,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }
}
