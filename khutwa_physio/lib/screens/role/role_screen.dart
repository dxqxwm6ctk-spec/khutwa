import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 03 Role: two radio cards (patient / therapist), a note that the choice is
/// fixed, and Continue. The choice is carried as [UserRole] `extra` to
/// `/auth`, which sends it to the backend's `otp/verify` call — the backend
/// only honors it for a brand-new phone number (an existing account keeps
/// its stored role), so re-picking a role on a returning login is harmless.
class RoleScreen extends StatefulWidget {
  const RoleScreen({super.key});

  @override
  State<RoleScreen> createState() => _RoleScreenState();
}

class _RoleScreenState extends State<RoleScreen> {
  UserRole role = UserRole.patient;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: KTopBar(onBack: () => context.go('/welcome')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 24, KSpace.screen, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.roleTitle, style: text.headlineSmall?.copyWith(fontSize: 28)),
              const SizedBox(height: 8),
              Text(t.roleSubtitle, style: text.bodyLarge?.copyWith(color: k.ink2)),
              const SizedBox(height: 28),
              _RoleCard(
                icon: TablerIcons.heart_handshake,
                title: t.rolePatient,
                meta: t.rolePatientMeta,
                selected: role == UserRole.patient,
                onTap: () => setState(() => role = UserRole.patient),
              ),
              const SizedBox(height: 12),
              _RoleCard(
                icon: TablerIcons.stethoscope,
                title: t.roleProvider,
                meta: t.roleProviderMeta,
                selected: role == UserRole.therapist,
                onTap: () => setState(() => role = UserRole.therapist),
              ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.md)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(TablerIcons.lock, size: 18, color: k.ink2),
                    const SizedBox(width: 10),
                    Expanded(child: Text(t.roleLockNote, style: TextStyle(fontSize: 14, color: k.ink2, height: 1.5))),
                  ],
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: () => context.go('/auth', extra: role),
                child: Text(t.continueLabel),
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
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: KCard(
        selected: selected,
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? k.accentSoft : k.surfaceSunken,
                borderRadius: BorderRadius.circular(KRadius.md),
              ),
              child: Icon(icon, size: 24, color: selected ? k.accentStrong : k.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
                  const SizedBox(height: 4),
                  Text(meta, style: TextStyle(fontSize: 15, color: k.ink2, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Padding(padding: const EdgeInsets.only(top: 11), child: KRadioDot(selected: selected)),
          ],
        ),
      ),
    );
  }
}
