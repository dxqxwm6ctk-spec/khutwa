import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 11 Request sent: an accent check (no confetti), the title, who was
/// notified, the reference / time / total, the auto-reassignment note, and
/// "Track session" / "Back to home".
class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final p = app.selectedProviderDetail;
    final a = app.lastCreatedAppointment;
    final appointmentId = a?['id'] as String?;
    final pending = a?['status'] == null || a?['status'] == 'PENDING';
    final at = DateTime.tryParse(a?['scheduledAt'] as String? ?? '')?.toLocal() ??
        (app.bookingSlot == null ? null : app.slotStart(app.bookingDay, app.bookingSlot!));
    final firstName = p == null ? '' : firstNameOf(p.name.pick(lang));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 32, KSpace.screen, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(color: k.accentSoft, shape: BoxShape.circle),
                        child: Icon(TablerIcons.check, size: 30, color: k.accentStrong),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(pending ? t.requestSentTitle : t.bookingConfirmedTitle, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28)),
                    const SizedBox(height: 8),
                    Text(t.requestSentBody(firstName), style: TextStyle(fontSize: 17, color: k.ink2, height: 1.6)),
                    const SizedBox(height: 24),
                    KCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Column(
                        children: [
                          _Line(
                            label: t.reference,
                            value: bookingRef(appointmentId ?? ''),
                            valueStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink, letterSpacing: .5),
                          ),
                          if (at != null) _Line(label: t.rowWhen, value: '${relativeDay(at, ar)} · ${clockTime(at, ar)}'),
                          _Line(label: t.total, value: '${money(app.lastBookingTotal)} ${currency(ar)} · ${t.cash}', last: true),
                        ],
                      ),
                    ),
                    if (pending) ...[
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(TablerIcons.arrows_exchange, size: 18, color: k.ink2),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t.autoReassignNote(firstName), style: TextStyle(fontSize: 14, color: k.ink2, height: 1.5))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              FilledButton(
                onPressed: () {
                  if (appointmentId != null) app.openTracking(appointmentId, app.selectedProviderId);
                  context.push('/track');
                },
                child: Text(t.trackSession),
              ),
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: k.ink,
                  minimumSize: const Size.fromHeight(48),
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                onPressed: () => context.go('/home'),
                child: Text(t.backToHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.valueStyle, this.last = false});

  final String label;
  final String value;
  final TextStyle? valueStyle;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: k.line))),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 14, color: k.ink2))),
          Text(value, style: valueStyle ?? TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink)),
        ],
      ),
    );
  }
}
