import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart' as pv;

import '../core/format.dart';
import '../l10n/app_localizations.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';

/// Sheets and dialogs shared by the tracking and bookings screens: rate
/// (14b), cancel (12c), reschedule (15) and the receipt.

// ---------------------------------------------------------------------------
// Rate

/// 14b: five 40px stars with a label, an optional comment, and "Send".
/// Returns true once the review is saved.
Future<bool> showRateSheet(BuildContext context, {required String appointmentId, required String therapistName}) async {
  final sent = await showKSheet<bool>(
    context,
    builder: (_) => _RateSheet(appointmentId: appointmentId, therapistName: therapistName),
  );
  if (sent == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.ratingSent)));
  }
  return sent == true;
}

class _RateSheet extends StatefulWidget {
  const _RateSheet({required this.appointmentId, required this.therapistName});

  final String appointmentId;
  final String therapistName;

  @override
  State<_RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<_RateSheet> {
  int stars = 0;
  bool sending = false;
  final comment = TextEditingController();

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    setState(() => sending = true);
    final ok = await app.submitReview(widget.appointmentId, stars: stars, text: comment.text.trim());
    if (!mounted) return;
    setState(() => sending = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final labels = [t.rate1, t.rate2, t.rate3, t.rate4, t.rate5];
    return KSheet(
      title: t.rateTitle(firstNameOf(widget.therapistName)),
      primary: KPrimaryButton(label: t.sendRating, loading: sending, onPressed: stars == 0 ? null : _send),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                Semantics(
                  button: true,
                  selected: i <= stars,
                  label: labels[i - 1],
                  excludeSemantics: true,
                  child: IconButton(
                    onPressed: () => setState(() => stars = i),
                    iconSize: 40,
                    icon: Icon(
                      i <= stars ? TablerIcons.star_filled : TablerIcons.star,
                      color: i <= stars ? k.clay : k.lineStrong,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 26,
            child: Center(
              child: Text(stars == 0 ? '' : labels[stars - 1], style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
            ),
          ),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink),
              children: [
                TextSpan(text: '${t.commentLabel} '),
                TextSpan(text: t.optionalTag, style: TextStyle(fontWeight: FontWeight.w400, color: k.ink3)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          TextField(controller: comment, minLines: 3, maxLines: 5, style: TextStyle(fontSize: 16, color: k.ink, height: 1.6)),
          const SizedBox(height: 10),
          Text(t.rateFirstNameNote, style: TextStyle(fontSize: 13, color: k.ink2)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cancel

/// 12c: confirms a cancellation. Inside the late window it explains the fee
/// in a `warningSoft` block. "Keep" is the primary action; cancelling is a
/// destructive text button. Returns true when the booking was cancelled.
Future<bool> showCancelDialog(
  BuildContext context, {
  required String appointmentId,
  required String status,
  DateTime? scheduledAt,
}) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final t = AppLocalizations.of(context)!;
  final fee = app.lateCancelFeeFor(status, scheduledAt);
  final request = status == 'PENDING';
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      final k = ctx.k;
      return Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(request ? t.cancelRequestTitle : t.cancelTitle, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                fee > 0 ? t.cancelLateBody(app.lateCancelWindowHours) : t.cancelFreeBody,
                style: TextStyle(fontSize: 16, color: k.ink2, height: 1.6),
              ),
              if (fee > 0) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: k.warningSoft, borderRadius: BorderRadius.circular(KRadius.md)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(TablerIcons.alert_triangle, size: 20, color: k.warningInk),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(t.cancelFeeWarning(money(fee)), style: TextStyle(fontSize: 15, color: k.warningInk, height: 1.5)),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.keepBooking)),
              const SizedBox(height: 6),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: k.error, minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(fee > 0 ? t.cancelWithFee : (request ? t.cancelRequest : t.cancelBooking)),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (ok != true || !context.mounted) return false;
  final cancelled = await app.cancelAppointment(appointmentId);
  if (cancelled && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastCancelled)));
  }
  return cancelled;
}

// ---------------------------------------------------------------------------
// Receipt

/// The receipt for a visit: date, therapist, the fee lines and the total,
/// paid in cash.
Future<void> showReceiptSheet(BuildContext context, Map<String, dynamic> appointment) {
  return showKSheet<void>(
    context,
    builder: (ctx) {
      final t = AppLocalizations.of(ctx)!;
      final k = ctx.k;
      final ar = Localizations.localeOf(ctx).languageCode == 'ar';
      int n(String key) => (appointment[key] as num?)?.toInt() ?? 0;
      final at = DateTime.tryParse(appointment['scheduledAt'] as String? ?? '')?.toLocal();
      final therapist = ((appointment['therapist'] as Map<String, dynamic>?)?['user'] as Map<String, dynamic>?)?['name'] as String? ?? '';
      final total = n('fee') + n('transportFee') + n('carriedLateFees') - n('promoDiscount');
      Widget line(String label, String value, {bool bold = false}) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(child: Text(label, style: TextStyle(fontSize: bold ? 17 : 15, fontWeight: bold ? FontWeight.w600 : FontWeight.w400, color: k.ink))),
                Text(value, style: TextStyle(fontSize: bold ? 17 : 15, fontWeight: bold ? FontWeight.w600 : FontWeight.w400, color: k.ink)),
              ],
            ),
          );
      return KSheet(
        title: t.receipt,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [bookingRef(appointment['id'] as String? ?? ''), if (at != null) '${dayMonth(at, ar)} · ${clockTime(at, ar)}', therapist]
                    .where((s) => s.isNotEmpty)
                    .join(' · '),
                style: TextStyle(fontSize: 14, color: k.ink2),
              ),
              const SizedBox(height: 12),
              line(t.sessionFee, money(n('fee'))),
              if (n('transportFee') > 0) line(t.transportFee, money(n('transportFee'))),
              if (n('carriedLateFees') > 0) line(t.lateFeeLine, money(n('carriedLateFees'))),
              Divider(color: k.lineStrong, height: 20),
              line(t.total, '${money(total)} ${currency(ar)}', bold: true),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(TablerIcons.cash, size: 18, color: k.ink2),
                  const SizedBox(width: 8),
                  Text(t.paidCash, style: TextStyle(fontSize: 14, color: k.ink2)),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Reschedule

/// 15: the current time, a day strip and slot grid, a note that the other
/// side is told, and a primary button carrying the new time. Busy ranges
/// come from the therapist's calendar (bookings + blocked time); the
/// booking's own current slot doesn't count against it.
Future<void> showRescheduleSheet(
  BuildContext context, {
  required String appointmentId,
  required String therapistId,
  required int durationMinutes,
  DateTime? current,
  String otherName = '',
}) async {
  final t = AppLocalizations.of(context)!;
  final moved = await showKSheet<bool>(
    context,
    builder: (_) => _RescheduleSheet(
      appointmentId: appointmentId,
      therapistId: therapistId,
      durationMinutes: durationMinutes,
      current: current,
      otherName: otherName,
    ),
  );
  if (moved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.rescheduledToast(firstNameOf(otherName)))));
  }
}

class _RescheduleSheet extends StatefulWidget {
  const _RescheduleSheet({
    required this.appointmentId,
    required this.therapistId,
    required this.durationMinutes,
    required this.otherName,
    this.current,
  });

  final String appointmentId;
  final String therapistId;
  final int durationMinutes;
  final String otherName;
  final DateTime? current;

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
  static const _dowAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  List<(DateTime, DateTime)>? _busy;
  int _day = 0;
  String? _slot;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final app = pv.Provider.of<AppState>(context, listen: false);
    app.therapistBusy(widget.therapistId).then((b) {
      if (!mounted) return;
      final cur = widget.current;
      setState(() => _busy = [
            for (final r in b)
              if (cur == null || !r.$1.isAtSameMomentAs(cur)) r,
          ]);
    }).catchError((_) {
      if (mounted) setState(() => _busy = const []);
    });
  }

  DateTime _date(int i) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + i);
  }

  bool _open(AppState app, DateTime day, String slot) {
    final start = app.slotStart(day, slot);
    if (!start.isAfter(DateTime.now())) return false;
    final end = start.add(Duration(minutes: widget.durationMinutes));
    return !(_busy ?? const []).any((r) => r.$1.isBefore(end) && r.$2.isAfter(start));
  }

  String _dayName(DateTime d, bool ar) => ar ? _dowAr[d.weekday - 1] : _dowEn[d.weekday - 1];

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = app.isArabic;
    final day = _date(_day);
    final picked = _slot == null ? null : app.slotStart(day, _slot!);

    return KSheet(
      title: t.rescheduleTitle,
      primary: KPrimaryButton(
        label: picked == null ? t.pickNewTime : t.confirmNewTime('${_dayName(picked, ar)} ${picked.day} · ${clockTime(picked, ar)}'),
        loading: _saving,
        onPressed: picked == null
            ? null
            : () async {
                setState(() => _saving = true);
                final ok = await app.reschedule(widget.appointmentId, picked);
                if (!context.mounted) return;
                setState(() => _saving = false);
                if (ok) Navigator.of(context).pop(true);
              },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.current != null) ...[
            Text(
              t.currentTime('${_dayName(widget.current!, ar)} ${widget.current!.day} · ${clockTime(widget.current!, ar)}'),
              style: TextStyle(fontSize: 15, color: k.ink2),
            ),
            const SizedBox(height: 16),
          ],
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppState.bookingDays,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final d = _date(i);
                return KDayTile(
                  name: i == 0 ? (ar ? 'اليوم' : 'Today') : _dayName(d, ar),
                  number: '${d.day}',
                  selected: i == _day,
                  enabled: _busy == null || AppState.bookingSlotIds.any((s) => _open(app, d, s)),
                  onTap: () => setState(() {
                    _day = i;
                    _slot = null;
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          if (_busy == null)
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 44,
              children: [for (var i = 0; i < 8; i++) const KSkeleton(height: 44)],
            )
          else
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 44,
              children: [
                for (final slot in AppState.bookingSlotIds)
                  KSlotTile(
                    label: clockTime(app.slotStart(day, slot), ar),
                    open: _open(app, day, slot),
                    selected: _slot == slot,
                    takenLabel: t.slotTaken,
                    onTap: () => setState(() => _slot = slot),
                  ),
              ],
            ),
          if (widget.otherName.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(TablerIcons.bell, size: 18, color: k.ink2),
                const SizedBox(width: 8),
                Expanded(child: Text(t.rescheduleNote(firstNameOf(widget.otherName)), style: TextStyle(fontSize: 14, color: k.ink2))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
