import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final String currentName;
  final bool remindersEnabled;
  final ValueChanged<String> onSaveName;
  final ValueChanged<bool> onToggleReminders;

  const SettingsScreen({
    super.key,
    required this.currentName,
    required this.remindersEnabled,
    required this.onSaveName,
    required this.onToggleReminders,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentName != widget.currentName && _nameController.text != widget.currentName) {
      _nameController.text = widget.currentName;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 108),
      children: [
        const EyebrowText('Personal preferences'),
        const SizedBox(height: 6),
        const Text(
          'Settings',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700, letterSpacing: -0.9),
        ),
        const SizedBox(height: 4),
        const Text(
          'Manage your local profile and preferences.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        SurfaceCard(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your name', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    const Text(
                      'This name appears in your welcome message.',
                      style: TextStyle(fontSize: 10, color: AppColors.muted),
                    ),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameController,
                            maxLength: 32,
                            decoration: InputDecoration(
                              counterText: '',
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(color: Color(0xFFDFE2EB)),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PrimaryButton(
                          label: 'Save',
                          onPressed: () {
                            final trimmed = _nameController.text.trim();
                            if (trimmed.isEmpty) {
                              showAppToast(context, 'Please enter your name');
                              return;
                            }
                            widget.onSaveName(trimmed);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Daily reminders', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          SizedBox(height: 4),
                          Text(
                            'Save your daily reminder preference on this device.',
                            style: TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: widget.remindersEnabled,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primary,
                      onChanged: widget.onToggleReminders,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Storage mode', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          SizedBox(height: 4),
                          Text(
                            'Your profile and habits are stored locally on this device.',
                            style: TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Local storage',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: AppColors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.line),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('About HabitFlow', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          SizedBox(height: 4),
                          Text(
                            'Build better habits, one day at a time.',
                            style: TextStyle(fontSize: 10, color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                    EyebrowText('Version 1.0'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
