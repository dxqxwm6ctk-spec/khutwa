import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../models/bi.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';

/// Lets either side move a booking to another free slot in the next week.
/// Busy ranges come from the therapist's calendar (bookings + blocked time);
/// the booking's own current slot doesn't count against it.
Future<void> showRescheduleSheet(
  BuildContext context, {
  required String appointmentId,
  required String therapistId,
  required int durationMinutes,
  DateTime? current,
}) async {
  final ar = pv.Provider.of<AppState>(context, listen: false).isArabic;
  final moved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _RescheduleSheet(
      appointmentId: appointmentId,
      therapistId: therapistId,
      durationMinutes: durationMinutes,
      current: current,
    ),
  );
  if (moved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ar ? 'تم تغيير الموعد وإبلاغ الطرف الآخر' : 'Moved — the other side has been notified')),
    );
  }
}

class _RescheduleSheet extends StatefulWidget {
  const _RescheduleSheet({
    required this.appointmentId,
    required this.therapistId,
    required this.durationMinutes,
    this.current,
  });

  final String appointmentId;
  final String therapistId;
  final int durationMinutes;
  final DateTime? current;

  @override
  State<_RescheduleSheet> createState() => _RescheduleSheetState();
}

class _RescheduleSheetState extends State<_RescheduleSheet> {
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

  DateTime get _dayDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + _day);
  }

  bool _open(AppState app, String slot) {
    final start = app.slotStart(_dayDate, slot);
    if (!start.isAfter(DateTime.now())) return false;
    final end = start.add(Duration(minutes: widget.durationMinutes));
    return !(_busy ?? const []).any((r) => r.$1.isBefore(end) && r.$2.isAfter(start));
  }

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    final ar = app.isArabic;
    const dowAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'تغيير الموعد' : 'Reschedule', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AppState.bookingDays,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = DateTime(now.year, now.month, now.day + i);
                  final sel = i == _day;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _day = i;
                      _slot = null;
                    }),
                    child: Container(
                      width: 58,
                      decoration: BoxDecoration(
                        color: sel ? KColors.tealTint : Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: sel ? KColors.teal : KColors.cardBorder, width: 1.5),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(ar ? dowAr[d.weekday - 1] : dowEn[d.weekday - 1],
                              style: TextStyle(fontSize: 11, color: sel ? KColors.teal : KColors.muted)),
                          Text(localizeNumber(d.day, app.lang),
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: sel ? KColors.teal : KColors.ink)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            if (_busy == null)
              const Padding(padding: EdgeInsets.all(20), child: Center(child: CircularProgressIndicator()))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final slot in AppState.bookingSlotIds)
                    ChoiceChip(
                      label: Text(ar ? arabicDigits(slot) : slot),
                      selected: _slot == slot,
                      onSelected: _open(app, slot) ? (_) => setState(() => _slot = slot) : null,
                    ),
                ],
              ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: _slot == null || _saving
                  ? null
                  : () async {
                      setState(() => _saving = true);
                      final ok = await app.reschedule(widget.appointmentId, app.slotStart(_dayDate, _slot!));
                      if (!context.mounted) return;
                      setState(() => _saving = false);
                      if (ok) Navigator.of(context).pop(true);
                    },
              child: Text(ar ? 'تأكيد الموعد الجديد' : 'Confirm new time'),
            ),
          ],
        ),
      ),
    );
  }
}
