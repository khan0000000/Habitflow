import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';

class AddEditHabitScreen extends StatefulWidget {
  final HabitModel? existingHabit;

  const AddEditHabitScreen({super.key, this.existingHabit});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late String _category;
  late TimeOfDay _reminderTime;

  final List<String> _categories = [
    'Reading',
    'Exercise',
    'Study',
    'Health',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingHabit?.title ?? '',
    );
    _category = widget.existingHabit?.category ?? 'Reading';
    _reminderTime =
        widget.existingHabit?.reminderTime ?? const TimeOfDay(hour: 8, minute: 0);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() => _reminderTime = picked);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final habit = HabitModel(
      id: widget.existingHabit?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      category: _category,
      reminderTime: _reminderTime,
      streakDays: widget.existingHabit?.streakDays ?? 0,
      isCompletedToday: widget.existingHabit?.isCompletedToday ?? false,
    );

    Navigator.pop(context, habit);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingHabit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Habit' : 'Add New Habit'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(title: 'Habit Title'),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'e.g., Read 20 pages or Drink 8 glasses of water',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a habit title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Category'),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _categories.map((cat) {
                    final selected = _category == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppColors.primarySoft,
                      onSelected: (_) => setState(() => _category = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Reminder Time'),
                const SizedBox(height: AppSpacing.xs),
                OutlinedButton.icon(
                  onPressed: _pickReminderTime,
                  icon: const Icon(Icons.alarm),
                  label: Text(_reminderTime.format(context)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(isEditing ? 'Save Changes' : 'Save Habit'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
