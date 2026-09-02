import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';

/// Landing screen shown before the app's main flow: brand lockup, tagline
/// and language picker, mirroring the design canvas's top section
/// (Khutwa Provider App.dc.html, lines ~31-45).
class WelcomeScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const WelcomeScreen({super.key, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final arabic = appState.arabic;
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(14)),
                    child: const Text('خ', style: TextStyle(color: AppColors.bgCream, fontSize: 20, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(t.brand, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600, color: AppColors.ink, height: 1)),
                      const SizedBox(height: 2),
                      Text(t.forTherapists,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.6, color: AppColors.orange)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                t.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w400, color: AppColors.muted, height: 1.65),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LangButton(label: 'عربي', selected: arabic, onTap: () => appState.toggleLanguage(true)),
                    _LangButton(label: 'English', selected: !arabic, onTap: () => appState.toggleLanguage(false)),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              PrimaryButton(
                label: t.getStarted,
                onPressed: () => context.go('/today'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.teal : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? AppColors.bgCream : AppColors.muted),
        ),
      ),
    );
  }
}
