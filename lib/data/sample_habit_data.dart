import 'package:flutter/material.dart';
import '../models/habit_model.dart';

final List<HabitModel> sampleHabits = [
  const HabitModel(
    id: 'h1',
    title: 'Read 15 Pages of Book',
    category: 'Reading',
    reminderTime: TimeOfDay(hour: 7, minute: 30),
    streakDays: 7,
    isCompletedToday: true,
  ),
  const HabitModel(
    id: 'h2',
    title: '30-Minute Morning Exercise',
    category: 'Exercise',
    reminderTime: TimeOfDay(hour: 8, minute: 15),
    streakDays: 5,
    isCompletedToday: false,
  ),
  const HabitModel(
    id: 'h3',
    title: 'Focused Study Block (1 Hour)',
    category: 'Study',
    reminderTime: TimeOfDay(hour: 16, minute: 0),
    streakDays: 10,
    isCompletedToday: false,
  ),
  const HabitModel(
    id: 'h4',
    title: 'Drink 8 Glasses of Water',
    category: 'Health',
    reminderTime: TimeOfDay(hour: 19, minute: 0),
    streakDays: 4,
    isCompletedToday: false,
  ),
];
