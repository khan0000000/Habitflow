import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  final ValueChanged<String> onContinue;

  const OnboardingScreen({super.key, required this.onContinue});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      showAppToast(context, 'Please enter your name');
      return;
    }
    widget.onContinue(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 410),
              child: SurfaceCard(
                padding: const EdgeInsets.symmetric(horizontal: 29, vertical: 37),
                borderRadius: BorderRadius.circular(25),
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
                    const EyebrowText('A fresh start, every day'),
                    const SizedBox(height: 8),
                    const Text(
                      'What should we call you?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your name makes HabitFlow feel personal. It is saved on this device and is not used to create an online account.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: AppColors.muted, height: 1.8),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controller,
                      maxLength: 32,
                      textAlign: TextAlign.center,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleSubmit(),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'e.g. Ali',
                        hintStyle: const TextStyle(fontSize: 12, color: AppColors.muted),
                        contentPadding: const EdgeInsets.all(13),
                        border: OutlineInputBorder(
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
                    PrimaryButton(
                      label: 'Continue to Home',
                      icon: LucideIcons.arrowRight,
                      expand: true,
                      onPressed: _handleSubmit,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No login. No registration. Your data stays on this device.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 9, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
