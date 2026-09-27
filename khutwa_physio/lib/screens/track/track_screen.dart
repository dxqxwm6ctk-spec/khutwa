import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/attachments.dart';
import '../../widgets/booking_sheets.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/khutwa_map.dart';

/// Average city driving speed used to estimate the arrival time from the
/// therapist's shared position.
const _etaKmPerHour = 25.0;

/// 12 Tracking. One screen that follows the booking through its states:
/// 12a a vertical timeline while pending / confirmed / arrived / in
/// session, 12b the live map while the therapist is on the way, and 12d
/// the summary after the session.
class TrackScreen extends StatefulWidget {
  const TrackScreen({super.key});

  @override
  State<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends State<TrackScreen> {
  Timer? _poll;

  /// Opened with no booking picked and the patient has none coming up.
  bool _nothingToTrack = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.selectedProviderDetail == null && app.selectedProviderId.isNotEmpty) {
        app.loadSelectedProvider();
      }
      _pickBookingIfNeeded(app);
      app.loadConfig();
    });
    // Refresh every 10 s: the timeline follows the therapist's actions, and
    // while they're on the way the map pin follows their shared position.
    _poll = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) pv.Provider.of<AppState>(context, listen: false).loadTrackedAppointment();
    });
  }

  /// Opened without a booking picked (after a refresh or from a link):
  /// follow the patient's next upcoming one.
  Future<void> _pickBookingIfNeeded(AppState app) async {
    if (app.trackedAppointmentId == null) {
      await app.loadBookings();
      final next = app.upcomingBookings.firstOrNull;
      if (next == null) {
        if (mounted) setState(() => _nothingToTrack = true);
        return;
      }
      app.openTracking(next.id, next.providerId);
    }
    await app.loadTrackedAppointment();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  void _back() => context.canPop() ? context.pop() : context.go('/bookings');

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context);
    final a = app.trackedAppointment;
    if (a == null && _nothingToTrack) {
      final t = AppLocalizations.of(context)!;
      return Scaffold(
        appBar: KTopBar(onBack: _back),
        body: Padding(
          padding: const EdgeInsets.only(top: 80),
          child: KEmptyState(
            icon: TablerIcons.calendar,
            title: t.noBookingsTitle,
            body: t.noBookingsBody,
            actionLabel: t.findTherapist,
            onAction: () => context.go('/search'),
          ),
        ),
      );
    }
    if (a == null) {
      return Scaffold(
        appBar: KTopBar(onBack: _back),
        body: const Padding(
          padding: EdgeInsets.all(KSpace.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KSkeleton(width: 120, height: 28),
              SizedBox(height: 16),
              KSkeleton(width: 260, height: 24),
              SizedBox(height: 10),
              KSkeleton(width: 200, height: 16),
              SizedBox(height: 28),
              KSkeleton(height: 220),
            ],
          ),
        ),
      );
    }
    final v = _Tracked(a, app.selectedProviderDetail?.name.pick(app.lang));
    return switch (v.status) {
      'EN_ROUTE' => _OnTheWay(v: v, onBack: _back),
      'DONE' => _AfterSession(v: v, onBack: _back),
      _ => _Timeline(v: v, onBack: _back),
    };
  }
}

/// The fields every tracking layout reads from the appointment.
class _Tracked {
  _Tracked(this.raw, String? providerName) {
    final therapistUser = (raw['therapist'] as Map<String, dynamic>?)?['user'] as Map<String, dynamic>?;
    therapistName = providerName ?? therapistUser?['name'] as String? ?? '';
    phone = therapistUser?['phone'] as String? ?? '';
    for (final h in (raw['statusHistory'] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>()) {
      history[h['status'] as String] = DateTime.parse(h['createdAt'] as String).toLocal();
    }
  }

  final Map<String, dynamic> raw;
  late final String therapistName;
  late final String phone;
  final history = <String, DateTime>{};

  String get id => raw['id'] as String? ?? '';
  String get status => raw['status'] as String? ?? 'PENDING';
  String get therapistId => raw['therapistId'] as String? ?? '';
  bool get home => raw['mode'] != 'ONLINE';
  int get durationMinutes => (raw['durationMinutes'] as num?)?.toInt() ?? 60;
  DateTime? get scheduledAt => DateTime.tryParse(raw['scheduledAt'] as String? ?? '')?.toLocal();
  DateTime? get expiresAt => DateTime.tryParse(raw['requestExpiresAt'] as String? ?? '')?.toLocal();
  int _n(String k) => (raw[k] as num?)?.toInt() ?? 0;
  int get total => _n('fee') + _n('transportFee') + _n('carriedLateFees') - _n('promoDiscount');
  bool get canChange => status == 'PENDING' || status == 'CONFIRMED';
  bool get reviewed => raw['review'] != null;
  List<VisitFile> get files => [
    for (final f in (raw['files'] as List<dynamic>? ?? const [])) VisitFile.fromJson(f as Map<String, dynamic>),
  ];

  LatLng? get homePoint {
    final address = raw['address'] as Map<String, dynamic>?;
    if (address?['lat'] == null || address?['lng'] == null) return null;
    return LatLng((address!['lat'] as num).toDouble(), (address['lng'] as num).toDouble());
  }

  LatLng? get livePoint {
    if (raw['therapistLat'] == null || raw['therapistLng'] == null) return null;
    return LatLng((raw['therapistLat'] as num).toDouble(), (raw['therapistLng'] as num).toDouble());
  }

  String when(bool ar) {
    final at = scheduledAt;
    return at == null ? '' : '${relativeDay(at, ar)} · ${clockTime(at, ar)}';
  }
}

// ---------------------------------------------------------------------------
// 12a: timeline

class _Timeline extends StatelessWidget {
  const _Timeline({required this.v, required this.onBack});

  final _Tracked v;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final name = firstNameOf(v.therapistName);
    final ended = v.status == 'CANCELLED' || v.status == 'DECLINED';

    final (String title, String body) = switch (v.status) {
      'PENDING' => (t.trackPendingTitle(name), t.trackPendingBody),
      'CONFIRMED' => (t.trackConfirmedTitle(name), t.trackConfirmedBody),
      'ARRIVED' => (t.trackArrivedTitle(name), t.trackArrivedBody),
      'IN_SESSION' => (t.trackInSessionTitle, ''),
      'DECLINED' => (t.trackDeclinedTitle(name), t.trackEndedBody),
      _ => (t.trackCancelledTitle, t.trackEndedBody),
    };
    final stage = visitStageFromBackend(v.status);
    final expiresIn = v.expiresAt?.difference(DateTime.now()).inMinutes;

    // Steps: requested, accepted, on the way, started, completed.
    const order = ['PENDING', 'CONFIRMED', 'EN_ROUTE', 'IN_SESSION', 'DONE'];
    final reached = switch (v.status) {
      'ARRIVED' => 2,
      _ => order.indexOf(v.status).clamp(0, 4),
    };
    String at(String s) => v.history[s] == null ? '' : '${relativeDay(v.history[s]!, ar)} ${clockTime(v.history[s]!, ar)}';
    final steps = [
      (t.stepRequested, at('PENDING')),
      (
        v.status == 'PENDING' ? t.stepAwaiting : t.stepAccepted,
        v.status == 'PENDING' && expiresIn != null && expiresIn > 0 ? t.requestExpiresIn(expiresIn) : at('CONFIRMED'),
      ),
      (t.stepOnTheWay, v.status == 'PENDING' || v.status == 'CONFIRMED' ? t.stepOnTheWayMeta(name) : at('EN_ROUTE')),
      (t.stepStarted, at('IN_SESSION')),
      (t.stepCompleted, ''),
    ];

    return Scaffold(
      appBar: KTopBar(title: bookingRef(v.id), onBack: onBack),
      body: RefreshIndicator(
        onRefresh: app.loadTrackedAppointment,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KStatusChip(stage: stage, label: v.status == 'PENDING' ? t.awaitingAcceptance : null),
            ),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            if (body.isNotEmpty) ...[const SizedBox(height: 4), Text(body, style: TextStyle(fontSize: 15, color: k.ink2, height: 1.5))],
            if (!ended) ...[
              const SizedBox(height: 20),
              for (var i = 0; i < steps.length; i++)
                _VerticalStep(
                  title: steps[i].$1,
                  meta: steps[i].$2,
                  state: i < reached
                      ? _Step.done
                      : i == reached
                      ? (v.status == 'PENDING' ? _Step.waiting : _Step.current)
                      : _Step.future,
                  last: i == steps.length - 1,
                ),
            ],
            const SizedBox(height: 20),
            _TherapistCard(
              v: v,
              subtitle: '${v.when(ar)} · ${v.home ? t.homeVisit : t.onlineSession}',
              showCall: v.status != 'PENDING' && !ended,
              showChat: !ended,
            ),
            if (!ended && (v.files.isNotEmpty || v.canChange)) ...[
              const SizedBox(height: 20),
              Text(
                t.attachments,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink2),
              ),
              const SizedBox(height: 10),
              AttachmentList(appointmentId: v.id, files: v.files, canUpload: v.canChange),
            ],
          ],
        ),
      ),
      bottomNavigationBar: ended
          ? KStickyBar(
              action: FilledButton(onPressed: () => context.go('/search'), child: Text(t.bookAgain)),
            )
          : v.canChange
          ? _ChangeBar(v: v)
          : null,
    );
  }
}

enum _Step { done, current, waiting, future }

class _VerticalStep extends StatelessWidget {
  const _VerticalStep({required this.title, required this.meta, required this.state, required this.last});

  final String title;
  final String meta;
  final _Step state;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final Widget dot = switch (state) {
      _Step.done => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle),
        child: Icon(TablerIcons.check, size: 14, color: k.onAccent),
      ),
      _Step.waiting => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: k.warning, shape: BoxShape.circle),
        child: Icon(TablerIcons.clock, size: 14, color: k.warningSoft),
      ),
      _Step.current => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: k.surface,
          shape: BoxShape.circle,
          border: Border.all(color: k.accent, width: 7),
        ),
      ),
      _Step.future => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: k.surface,
          shape: BoxShape.circle,
          border: Border.all(color: k.lineStrong, width: 2),
        ),
      ),
    };
    final on = state != _Step.future;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              dot,
              if (!last) Expanded(child: Container(width: 2, color: state == _Step.done ? k.accent : k.line)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.4,
                      fontWeight: state == _Step.current || state == _Step.waiting ? FontWeight.w600 : FontWeight.w500,
                      color: on ? k.ink : k.ink3,
                    ),
                  ),
                  if (meta.isNotEmpty) Text(meta, style: TextStyle(fontSize: 13, color: on ? k.ink2 : k.ink3)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TherapistCard extends StatelessWidget {
  const _TherapistCard({required this.v, required this.subtitle, this.showCall = true, this.showChat = true});

  final _Tracked v;
  final String subtitle;
  final bool showCall;

  /// Chat only exists while the two share an active booking.
  final bool showChat;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context, listen: false);
    final k = context.k;
    return KCard(
      child: Row(
        children: [
          KAvatar(initials: initialsOf(v.therapistName), mine: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  v.therapistName,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink),
                ),
                Text(subtitle, style: TextStyle(fontSize: 14, color: k.ink2)),
              ],
            ),
          ),
          if (showCall && v.phone.isNotEmpty) ...[
            KIconButton(icon: TablerIcons.phone, tooltip: t.callTherapist, borderColor: k.lineStrong, onPressed: () => callPhone(v.phone)),
            const SizedBox(width: 8),
          ],
          if (showChat)
            Tooltip(
              message: t.chat,
              child: Material(
                color: k.accentSoft,
                borderRadius: BorderRadius.circular(KRadius.md),
                child: InkWell(
                  borderRadius: BorderRadius.circular(KRadius.md),
                  onTap: () {
                    app.selectProvider(v.therapistId);
                    context.push('/chat');
                  },
                  child: SizedBox.square(dimension: 44, child: Icon(TablerIcons.message_circle, size: 22, color: k.accentStrong)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Reschedule (secondary) and cancel (destructive outline), side by side.
class _ChangeBar extends StatelessWidget {
  const _ChangeBar({required this.v});

  final _Tracked v;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    return Container(
      decoration: BoxDecoration(
        color: k.bg,
        border: Border(top: BorderSide(color: k.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), backgroundColor: k.surface),
                  onPressed: () => showRescheduleSheet(
                    context,
                    appointmentId: v.id,
                    therapistId: v.therapistId,
                    durationMinutes: v.durationMinutes,
                    current: v.scheduledAt,
                    otherName: v.therapistName,
                  ),
                  child: Text(t.reschedule),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: k.error,
                    side: BorderSide(color: k.errorLine),
                  ),
                  onPressed: () async {
                    final cancelled = await showCancelDialog(context, appointmentId: v.id, status: v.status, scheduledAt: v.scheduledAt);
                    if (cancelled && context.mounted) {
                      pv.Provider.of<AppState>(context, listen: false).loadTrackedAppointment();
                    }
                  },
                  child: Text(v.status == 'PENDING' ? t.cancelRequest : t.cancelBooking),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12b: on the way

class _OnTheWay extends StatelessWidget {
  const _OnTheWay({required this.v, required this.onBack});

  final _Tracked v;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final p = app.selectedProviderDetail;
    final home = v.homePoint, live = v.livePoint;
    final km = home != null && live != null ? const Distance().as(LengthUnit.Meter, home, live) / 1000 : null;
    final minutes = km == null ? null : (km / _etaKmPerHour * 60).ceil().clamp(1, 600);
    final arrival = minutes == null ? null : DateTime.now().add(Duration(minutes: minutes));
    final points = [?home, ?live];

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: app.loadTrackedAppointment,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 340,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: KhutwaMap(
                      // Rebuild when the pin set changes so the view refits.
                      key: ValueKey(points.length),
                      fitPoints: points.isEmpty ? null : points,
                      fitPadding: const EdgeInsets.fromLTRB(60, 90, 60, 110),
                      zoom: 14,
                      interactive: true,
                      layers: [
                        MarkerLayer(
                          markers: [
                            if (home != null)
                              Marker(
                                point: home,
                                width: 32,
                                height: 32,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: k.ink,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: k.surface, width: 2),
                                  ),
                                  child: Icon(TablerIcons.home, size: 16, color: k.bg),
                                ),
                              ),
                            if (live != null) Marker(point: live, width: 40, height: 40, child: const KLiveDot()),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Container(
                          decoration: BoxDecoration(color: k.surface, shape: BoxShape.circle, boxShadow: KShadow.e1),
                          child: KBackButton(onPressed: onBack),
                        ),
                      ),
                    ),
                  ),
                  if (arrival != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 16,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), boxShadow: KShadow.e1),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.etaLabel, style: TextStyle(fontSize: 13, color: k.ink2)),
                                  Text(
                                    clockTime(arrival, ar),
                                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: k.ink),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              t.etaMeta(minutes!, km!.toStringAsFixed(1)),
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.info),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(KSpace.screen, 20, KSpace.screen, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProgressBar(labels: [t.stepBooked, t.stepAccepted, t.stepOnTheWay, t.stepStarted, t.stepCompleted], current: 2),
                  const SizedBox(height: 20),
                  _TherapistCard(
                    v: v,
                    subtitle: [if (p != null) p.spec.pick(app.lang), if (p != null) p.rating.toStringAsFixed(1)].join(' · '),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: t.appointmentTitle,
                    child: Text(
                      v.when(ar),
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink),
                    ),
                  ),
                  _InfoRow(
                    label: t.paymentTitle,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(TablerIcons.cash, size: 18, color: k.ink2),
                        const SizedBox(width: 6),
                        Text(
                          '${t.cash} · ${money(v.total)} ${currency(ar)}',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink),
                        ),
                      ],
                    ),
                  ),
                  _InfoRow(
                    label: t.attachments,
                    last: true,
                    child: AttachmentList(appointmentId: v.id, files: v.files, canUpload: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The horizontal 5-step progress: done steps are accent checks, the
/// current step an `info` ring, future steps hollow.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.labels, required this.current});

  final List<String> labels;
  final int current;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Column(
      children: [
        Row(
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0) Expanded(child: Container(height: 2, color: i <= current ? k.accent : k.line)),
              if (i < current)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(color: k.accent, shape: BoxShape.circle),
                  child: Icon(TablerIcons.check, size: 14, color: k.onAccent),
                )
              else if (i == current)
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: k.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: k.info, width: 7),
                  ),
                )
              else
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: k.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: k.lineStrong, width: 2),
                  ),
                ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: Text(
                  labels[i],
                  textAlign: i == 0 ? TextAlign.start : (i == labels.length - 1 ? TextAlign.end : TextAlign.center),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: i == current ? FontWeight.w600 : FontWeight.w400,
                    color: i == current ? k.info : (i < current ? k.ink : k.ink3),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.child, this.last = false});

  final String label;
  final Widget child;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: k.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(label, style: TextStyle(fontSize: 14, color: k.ink2)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(alignment: AlignmentDirectional.centerStart, child: child),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 12d: after the session

class _AfterSession extends StatelessWidget {
  const _AfterSession({required this.v, required this.onBack});

  final _Tracked v;
  final VoidCallback onBack;

  String _band(AppLocalizations t, int score) => switch (score) {
    0 => t.painNone,
    <= 3 => t.painMild,
    <= 6 => t.painModerate,
    _ => t.painSevere,
  };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final elapsed = (v.raw['elapsedSeconds'] as num?)?.toInt();
    final pain = (v.raw['painScore'] as num?)?.toInt();
    final note = (ar ? v.raw['sessionNoteAr'] : v.raw['sessionNoteEn']) as String? ?? v.raw['sessionNoteAr'] as String? ?? '';
    final planCount = (v.raw['homePlanItems'] as List<dynamic>? ?? const []).length;

    Widget row(String label, String value, {bool last = false}) => Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: k.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 14, color: k.ink2)),
          ),
          Text(
            value,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: KTopBar(title: bookingRef(v.id), onBack: onBack),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: KStatusChip(stage: VisitStage.completed),
          ),
          const SizedBox(height: 12),
          Text(t.afterTitle, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          KCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                if (elapsed != null && elapsed > 0) row(t.rowDuration, t.minutesShort((elapsed / 60).round())),
                if (pain != null) row(t.rowPainAfter, t.painOf10(pain, _band(t, pain))),
                row(t.rowPaidCash, '${money(v.total)} ${currency(ar)}', last: true),
              ],
            ),
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(t.therapistNote(firstNameOf(v.therapistName)), style: TextStyle(fontSize: 14, color: k.ink2)),
            const SizedBox(height: 4),
            Text(note, style: TextStyle(fontSize: 17, color: k.ink, height: 1.6)),
          ],
          if (planCount > 0) ...[
            const SizedBox(height: 20),
            KCard(
              onTap: () => context.push('/program'),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: k.accentSoft, borderRadius: BorderRadius.circular(KRadius.md)),
                    child: Icon(TablerIcons.list_check, size: 22, color: k.accentStrong),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.homePlanReady,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink),
                        ),
                        Text(t.exercisesDaily(planCount), style: TextStyle(fontSize: 14, color: k.ink2)),
                      ],
                    ),
                  ),
                  Icon(kForwardIcon(context), size: 20, color: k.ink3),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!v.reviewed)
                FilledButton(
                  onPressed: () async {
                    if (await showRateSheet(context, appointmentId: v.id, therapistName: v.therapistName)) {
                      app.loadTrackedAppointment();
                    }
                  },
                  child: Text(t.rateSession),
                ),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: k.ink, minimumSize: const Size.fromHeight(48)),
                onPressed: () => showReceiptSheet(context, v.raw),
                icon: const Icon(TablerIcons.receipt, size: 20),
                label: Text(t.receipt),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
