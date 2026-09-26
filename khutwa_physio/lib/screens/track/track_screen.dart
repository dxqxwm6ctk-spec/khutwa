import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../models/visit.dart';
import '../../widgets/attachments.dart';
import '../../widgets/fake_map.dart';
import '../../widgets/khutwa_map.dart';
import '../../widgets/reschedule_sheet.dart';

class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.selectedProviderDetail == null && app.selectedProviderId.isNotEmpty) {
        app.loadSelectedProvider();
      }
      app.loadTrackedAppointment();
      app.loadConfig();
    });
    // Refresh every 10 s: the timeline follows the therapist's actions, and
    // while they're on the way the map pin follows their shared position.
    _poll = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) pv.Provider.of<AppState>(context, listen: false).loadTrackedAppointment();
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  static const _order = ['PENDING', 'CONFIRMED', 'EN_ROUTE', 'ARRIVED', 'IN_SESSION', 'DONE'];

  String _hm(DateTime t, bool ar) {
    final h12 = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final text = '$h12:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? (ar ? 'ص' : 'AM') : (ar ? 'م' : 'PM')}';
    return ar ? arabicDigits(text) : text;
  }

  Future<void> _confirmCancel(BuildContext context, AppState app, String id, bool ar, {int fee = 0}) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'إلغاء الحجز؟' : 'Cancel this booking?'),
        content: fee > 0
            ? Text(ar
                ? 'الموعد بعد أقل من ${app.lateCancelWindowHours} ساعات، لذلك يُضاف رسم إلغاء متأخر $fee د.أ يُدفع مع زيارتك القادمة.'
                : 'The visit is less than ${app.lateCancelWindowHours} hours away, so a $fee JOD late-cancellation fee applies, paid with your next visit.')
            : null,
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'تراجع' : 'Keep it')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(ar ? 'إلغاء الحجز' : 'Cancel booking', style: const TextStyle(color: KColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    if (await app.cancelAppointment(id) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.toastCancelled)));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';
    final p = app.selectedProviderDetail;
    final a = app.trackedAppointment;

    if (p == null || a == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final status = a['status'] as String? ?? 'PENDING';
    final ended = status == 'CANCELLED' || status == 'DECLINED';
    final history = <String, DateTime>{
      for (final h in (a['statusHistory'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
        h['status'] as String: DateTime.parse(h['createdAt'] as String).toLocal(),
    };
    final scheduledAt = DateTime.tryParse(a['scheduledAt'] as String? ?? '')?.toLocal();
    // EN_ROUTE is a legacy status no screen sets; treat it as confirmed.
    final reached = _order.indexOf(status);
    String when(String st, String fallback) => history[st] != null ? _hm(history[st]!, ar) : fallback;

    final steps = [
      (ar ? 'تم إرسال الطلب' : 'Request sent', when('PENDING', '')),
      (t.stepConfirmed, when('CONFIRMED', ar ? 'بانتظار موافقة الأخصائي' : 'Waiting for the therapist')),
      (t.stepOnTheWay, when('EN_ROUTE', '')),
      (ar ? 'وصل الأخصائي' : 'Therapist arrived', when('ARRIVED', scheduledAt == null ? '' : '${ar ? "الموعد" : "Scheduled"} ${_hm(scheduledAt, ar)}')),
      (t.stepArrived, when('IN_SESSION', '')),
      (t.stepComplete, when('DONE', ar ? 'بعد الجلسة' : 'After the session')),
    ];

    final headline = switch (status) {
      'PENDING' => ar ? 'بانتظار تأكيد ${p.name.pick(lang)}' : 'Waiting for ${p.name.pick(lang)} to confirm',
      'CONFIRMED' => ar ? '${p.name.pick(lang)} أكّد موعدك' : '${p.name.pick(lang)} confirmed your visit',
      'EN_ROUTE' => ar ? '${p.name.pick(lang)} في الطريق إليك' : '${p.name.pick(lang)} is on the way',
      'ARRIVED' => ar ? '${p.name.pick(lang)} وصل' : '${p.name.pick(lang)} has arrived',
      'IN_SESSION' => ar ? 'الجلسة جارية' : 'Session in progress',
      'DONE' => ar ? 'اكتملت الجلسة' : 'Session complete',
      'DECLINED' => ar ? 'تعذّر على الأخصائي قبول الحجز' : 'The therapist couldn\'t take this booking',
      _ => ar ? 'تم إلغاء الحجز' : 'Booking cancelled',
    };
    var pill = scheduledAt == null
        ? ''
        : '${ar ? "الموعد" : "Visit at"} ${_hm(scheduledAt, ar)}';
    final canCancel = status == 'PENDING' || status == 'CONFIRMED';
    final address = a['address'] as Map<String, dynamic>?;
    final home = address?['lat'] != null && address?['lng'] != null
        ? LatLng((address!['lat'] as num).toDouble(), (address['lng'] as num).toDouble())
        : null;
    final live = status == 'EN_ROUTE' && a['therapistLat'] != null && a['therapistLng'] != null
        ? LatLng((a['therapistLat'] as num).toDouble(), (a['therapistLng'] as num).toDouble())
        : null;
    final km = home != null && live != null ? const Distance().as(LengthUnit.Meter, home, live) / 1000 : null;
    if (km != null) {
      pill = ar
          ? 'على بُعد ${arabicDigits(km.toStringAsFixed(1))} كم'
          : '${km.toStringAsFixed(1)} km away';
    }
    final mapPoints = [?home, ?live];
    final phone = ((a['therapist'] as Map<String, dynamic>?)?['user'] as Map<String, dynamic>?)?['phone'] as String? ?? '';

    return Scaffold(
      body: Column(
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              children: [
                if (mapPoints.isEmpty)
                  const FakeMapBackground()
                else
                  KhutwaMap(
                    // Rebuild when the pin set changes so the view refits.
                    key: ValueKey(mapPoints.length),
                    fitPoints: mapPoints,
                    fitPadding: const EdgeInsets.fromLTRB(50, 90, 50, 60),
                    zoom: 15,
                    layers: [
                      MarkerLayer(markers: [
                        if (home != null)
                          Marker(
                            point: home,
                            width: 40,
                            height: 40,
                            alignment: Alignment.topCenter,
                            child: const Icon(Icons.home_rounded, size: 34, color: KColors.orange),
                          ),
                        if (live != null)
                          Marker(point: live, width: 30, height: 30, child: const MapDot(color: KColors.teal, icon: Icons.directions_car)),
                      ]),
                    ],
                  ),
                SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Material(
                        color: KColors.bg,
                        borderRadius: BorderRadius.circular(13),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(13),
                          onTap: () => context.pop(),
                          child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_rounded)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (pill.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: KColors.bg,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: KColors.cardBorder),
                        ),
                        child: Text(
                          pill,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: KColors.teal),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              transform: Matrix4.translationValues(0, -26, 0),
              decoration: const BoxDecoration(
                color: KColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 26),
              child: RefreshIndicator(
                onRefresh: app.loadTrackedAppointment,
                child: ListView(
                children: [
                  Center(
                    child: Container(width: 44, height: 4, decoration: BoxDecoration(color: KColors.dashedBorder, borderRadius: BorderRadius.circular(99))),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    headline,
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: ended ? KColors.error : KColors.ink),
                  ),
                  const SizedBox(height: 20),
                  if (!ended)
                  for (var i = 0; i < steps.length; i++)
                    _TimelineStep(
                      title: steps[i].$1,
                      meta: steps[i].$2,
                      done: i < reached || (i == reached && status == 'DONE'),
                      active: i == reached,
                      last: i == steps.length - 1,
                    ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: KColors.tealTint,
                          child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(p.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                        Material(
                          color: KColors.tealTint,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(phone.isEmpty ? t.callTherapist : '${t.callTherapist}: $phone'))),
                            child: const SizedBox(width: 46, height: 46, child: Icon(Icons.call_outlined, color: KColors.teal)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: KColors.teal,
                          borderRadius: BorderRadius.circular(15),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () => context.push('/chat'),
                            child: const SizedBox(width: 46, height: 46, child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(ar ? 'المرفقات' : 'Attachments', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  AttachmentList(
                    appointmentId: a['id'] as String,
                    files: [
                      for (final f in (a['files'] as List<dynamic>? ?? const []))
                        VisitFile.fromJson(f as Map<String, dynamic>),
                    ],
                    canUpload: !ended && status != 'DONE',
                  ),
                  const SizedBox(height: 12),
                  if (canCancel)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => showRescheduleSheet(
                            context,
                            appointmentId: a['id'] as String,
                            therapistId: p.id,
                            durationMinutes: (a['durationMinutes'] as num?)?.toInt() ?? 60,
                            current: scheduledAt,
                          ),
                          child: Text(ar ? 'تغيير الموعد' : 'Reschedule', style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        TextButton(
                          onPressed: () => _confirmCancel(context, app, a['id'] as String, ar,
                              fee: app.lateCancelFeeFor(status, scheduledAt)),
                          child: Text(t.cancelBooking, style: const TextStyle(color: KColors.error, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                ],
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({required this.title, required this.meta, required this.done, required this.active, required this.last});

  final String title;
  final String meta;
  final bool done;
  final bool active;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final on = done || active;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: on ? KColors.teal : KColors.surfaceMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: on ? KColors.teal : KColors.dashedBorder, width: 2),
                ),
                child: done ? const Icon(Icons.check_rounded, size: 12, color: Colors.white) : null,
              ),
              if (!last) Expanded(child: Container(width: 2, color: done ? KColors.teal : KColors.cardBorder)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14.5, fontWeight: active ? FontWeight.w700 : FontWeight.w600, color: on ? KColors.ink : KColors.mutedFainter)),
                  Text(meta, style: const TextStyle(fontSize: 12.5, color: KColors.mutedFaint)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
