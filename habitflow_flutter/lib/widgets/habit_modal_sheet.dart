import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/habit.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

class HabitModalSheet extends StatefulWidget {
  final Habit? initialHabit;
  final void Function(Habit savedHabit) onSave;

  const HabitModalSheet({
    super.key,
    this.initialHabit,
    required this.onSave,
  });

  @override
  State<HabitModalSheet> createState() => _HabitModalSheetState();
}

class _HabitModalSheetState extends State<HabitModalSheet> {
  late final TextEditingController _titleController;
  late String _selectedIcon;
  late String _reminderTime;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialHabit?.title ?? '');
    _selectedIcon = widget.initialHabit?.icon ?? 'book-open';
    _reminderTime = widget.initialHabit?.reminderTime ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    int hour = 8;
    int minute = 0;
    if (_reminderTime.contains(':')) {
      final parts = _reminderTime.split(':');
      hour = int.tryParse(parts[0]) ?? 8;
      minute = int.tryParse(parts[1]) ?? 0;
    }
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      setState(() => _reminderTime = '$hh:$mm');
    }
  }

  void _submit() {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      showAppToast(context, 'Please enter a habit name');
      return;
    }
    final existing = widget.initialHabit;
    final habit = Habit(
      id: existing?.id ?? 'habit-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      icon: _selectedIcon,
      reminderTime: _reminderTime,
      history: existing?.history ?? {},
    );
    widget.onSave(habit);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialHabit != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(21),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit habit' : 'Add a habit',
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 16, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Habit name',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF555E71)),
              ),
              const SizedBox(height: 7),
              TextField(
                controller: _titleController,
                maxLength: 50,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'e.g. Read for 20 minutes',
                  hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFDFE2EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFDFE2EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Choose an icon',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF555E71)),
              ),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                initialValue: _selectedIcon,
                items: kHabitIconOptions
                    .map(
                      (opt) => DropdownMenuItem<String>(
                        value: opt.key,
                        child: Row(
                          children: [
                            Icon(opt.icon, size: 16, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Text(opt.label, style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedIcon = value);
                },
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Color(0xFFDFE2EB)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Reminder time (optional)',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF555E71)),
              ),
              const SizedBox(height: 7),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(LucideIcons.clock, size: 15, color: AppColors.primary),
                      label: Text(
                        _reminderTime.isEmpty ? 'Set reminder time' : 'Reminder at $_reminderTime',
                        style: const TextStyle(fontSize: 12, color: AppColors.ink),
                      ),
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        side: const BorderSide(color: Color(0xFFDFE2EB)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                  if (_reminderTime.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => setState(() => _reminderTime = ''),
                      icon: const Icon(LucideIcons.x, size: 16, color: AppColors.muted),
                      tooltip: 'Clear time',
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 8),
                  PrimaryButton(
                    label: 'Save habit',
                    onPressed: _submit,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
