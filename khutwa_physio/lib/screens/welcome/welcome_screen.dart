import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 01 Welcome: logo and language toggle, a photo, the promise, and two
/// entry points (get started, or browse as a guest).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 4, KSpace.screen, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const KLogo(),
                  const Spacer(),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(44, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w400),
                    ),
                    onPressed: () => app.setLanguage(app.isArabic ? 'en' : 'ar'),
                    child: Text(app.isArabic ? 'English' : 'عربي'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              // Stands in for the welcome photo (a therapist with an older
              // patient at home) until the real one is supplied.
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.lg)),
                  alignment: Alignment.center,
                  child: const Opacity(opacity: .5, child: KLogoMark(size: 96)),
                ),
              ),
              const SizedBox(height: 32),
              Text(t.welcomeTitle, style: text.displaySmall),
              const SizedBox(height: 12),
              Text(t.welcomeSubtitle, style: text.bodyLarge?.copyWith(color: k.ink2)),
              const SizedBox(height: 28),
              FilledButton(onPressed: () => context.go('/role'), child: Text(t.getStarted)),
              const SizedBox(height: 10),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: k.ink,
                  minimumSize: const Size.fromHeight(48),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onPressed: () => context.go('/home'),
                child: Text(t.continueAsGuest),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
