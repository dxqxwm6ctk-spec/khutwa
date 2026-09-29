import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/phone_verify_sheet.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 10 Review & confirm (step 2 of 2): a summary card, the price breakdown,
/// cash shown as a fact rather than a choice, the cancellation policy with
/// its computed cutoff, and a sticky bar with the total and "Confirm".
class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  Future<void> _confirm(BuildContext context, AppState app) async {
    if (!await ensurePhoneVerified(context, PhoneVerifyReason.booking)) return;
    if (!context.mounted) return;
    final ok = await app.confirmBooking();
    if (!context.mounted) return;
    if (ok) {
      context.push('/confirm');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(app.bookingError ?? (app.isArabic ? 'حدث خطأ' : 'Something went wrong'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final p = app.selectedProviderDetail;
    final home = app.sessionType == SessionType.home;
    final unlicensed = p != null && !p.mohLicensed;
    final unit = currency(ar);

    if (p == null || app.bookingSlot == null) {
      return Scaffold(appBar: KTopBar(title: t.reviewTitle, onBack: () => context.pop()), body: const SizedBox());
    }

    final start = app.slotStart(app.bookingDay, app.bookingSlot!);
    final cutoff = start.subtract(Duration(hours: app.lateCancelWindowHours));
    final address = app.addresses.where((a) => a.id == app.bookingAddressId).firstOrNull;
    final member = app.selectedFamilyMemberId == 'self'
        ? null
        : app.familyMembers.where((m) => m.id == app.selectedFamilyMemberId).firstOrNull;
    final patient = member == null
        ? (app.userName ?? t.forMe)
        : '${member.name.pick(lang)} (${member.relation.pick(lang)})${ar ? '، ' : ', '}${member.age}';

    return Scaffold(
      appBar: KTopBar(title: t.reviewTitle, meta: t.stepOf(2, 2), onBack: () => context.pop()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          if (unlicensed) ...[
            p.isStudent ? KStudentNotice(university: p.university) : const KCuppingNotice(),
            const SizedBox(height: 8),
            // Booking an unlicensed practitioner needs the patient's explicit
            // acceptance of the disclaimer; the backend refuses without it
            // and records when it was given.
            CheckboxListTile(
              value: app.unlicensedDisclaimerAccepted,
              onChanged: (v) => app.setUnlicensedDisclaimerAccepted(v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(
                ar
                    ? 'قرأت إخلاء المسؤولية أعلاه وأوافق على أن خِطوة غير مسؤولة عن خدمة هذا الممارس غير المرخّص من وزارة الصحة.'
                    : "I've read the disclaimer above and agree that Khutwa isn't responsible for the service of this practitioner, who isn't licensed by the Ministry of Health.",
                style: TextStyle(fontSize: 13, height: 1.5, color: k.ink),
              ),
            ),
            const SizedBox(height: 12),
          ],
          KCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    KAvatar(initials: p.initials.pick(lang), mine: true, photoUrl: p.photoUrl),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.name.pick(lang), style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                          Text(p.spec.pick(lang), style: TextStyle(fontSize: 14, color: k.ink2)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Row(label: t.rowWhen, value: '${relativeDay(start, ar)} · ${clockTime(start, ar)}'),
                _Row(
                  label: t.rowType,
                  value: '${home ? t.homeVisit : t.onlineSession} · ${t.minutesShort(app.bookingDurationMinutes)}',
                ),
                if (home && address != null) _Row(label: t.rowAddress, value: '${address.title.pick(lang)} — ${address.detail.pick(lang)}'),
                _Row(label: t.rowPatient, value: patient, last: true),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(t.costTitle, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink2)),
          const SizedBox(height: 8),
          _PriceLine(label: t.sessionFee, value: money(app.bookingBasePrice)),
          if (app.bookingTransportFee > 0) _PriceLine(label: t.transportFee, value: money(app.bookingTransportFee)),
          if (app.outstandingLateFees > 0) _PriceLine(label: t.lateFeeLine, value: money(app.outstandingLateFees), caption: t.lateFeeCaption),
          const SizedBox(height: 8),
          Divider(color: k.lineStrong),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(t.total, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink))),
              Text('${money(app.bookingTotal)} $unit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.md)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(TablerIcons.cash, size: 24, color: k.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.cashTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                      const SizedBox(height: 2),
                      Text(t.cashBody, style: TextStyle(fontSize: 14, color: k.ink2, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: Icon(TablerIcons.info_circle, size: 18, color: k.ink2)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.cancelPolicy(
                    cutoff.day == start.day ? clockTime(cutoff, ar) : '${relativeDay(cutoff, ar)} ${clockTime(cutoff, ar)}',
                    app.lateCancelWindowHours,
                    money(app.lateCancelFee),
                  ),
                  style: TextStyle(fontSize: 14, color: k.ink2, height: 1.5),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: KStickyBar(
        label: t.totalCash,
        value: '${money(app.bookingTotal)} $unit',
        action: KPrimaryButton(
          label: t.confirmBooking,
          loading: app.bookingSubmitting,
          onPressed: unlicensed && !app.unlicensedDisclaimerAccepted ? null : () => _confirm(context, app),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: k.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 72, child: Text(label, style: TextStyle(fontSize: 14, color: k.ink2))),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink, height: 1.5))),
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.value, this.caption});

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: TextStyle(fontSize: 15, color: k.ink))),
              Text(value, style: TextStyle(fontSize: 15, color: k.ink)),
            ],
          ),
          if (caption != null) Text(caption!, style: TextStyle(fontSize: 13, color: k.ink2)),
        ],
      ),
    );
  }
}
