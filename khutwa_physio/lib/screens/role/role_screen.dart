import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// Shown before auth: lets the person choose whether they're using Khutwa as
/// a patient or as a therapist/doctor, then continues to phone/OTP. The
/// choice is carried as [UserRole] `extra` to `/auth`, which sends it to the
/// backend's `otp/verify` call — the backend only honors it for a brand-new
/// phone number (an existing account keeps its stored role), so re-picking a
/// role on a returning login is harmless.
class RoleScreen extends StatelessWidget {
  const RoleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: KColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.roleTitle,
                style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w600, height: 1.25, color: KColors.ink),
              ),
              const SizedBox(height: 12),
              Text(
                t.roleSubtitle,
                style: const TextStyle(fontSize: 15, height: 1.6, color: KColors.muted),
              ),
              const SizedBox(height: 32),
              _RoleCard(
                icon: Icons.self_improvement_rounded,
                title: t.rolePatient,
                meta: t.rolePatientMeta,
                background: KColors.teal,
                onTap: () => context.go('/auth', extra: UserRole.patient),
              ),
              const SizedBox(height: 16),
              _RoleCard(
                icon: Icons.medical_services_rounded,
                title: t.roleProvider,
                meta: t.roleProviderMeta,
                background: KColors.orange,
                onTap: () => context.go('/auth', extra: UserRole.therapist),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.meta,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String meta;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: KColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
              child: Icon(icon, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: KColors.ink)),
                  const SizedBox(height: 4),
                  Text(meta, style: const TextStyle(fontSize: 13, height: 1.5, color: KColors.muted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: KColors.dashedBorder),
          ],
        ),
      ),
    );
  }
}
