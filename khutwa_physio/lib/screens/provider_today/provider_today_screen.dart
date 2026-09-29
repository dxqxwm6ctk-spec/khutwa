import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../models/visit_request.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// The request response window on the server (REQUEST_TTL_MS), used to size
/// the countdown bar.
const _requestWindow = Duration(minutes: 15);

/// 20 Today (therapist): date and greeting, the "accepting requests" switch
/// card, a figures row, new requests with a live countdown, and today's
/// schedule. 20b is the paused / no-visits state.
class ProviderTodayScreen extends StatefulWidget {
  const ProviderTodayScreen({super.key});

  @override
  State<ProviderTodayScreen> createState() => _ProviderTodayScreenState();
}

class _ProviderTodayScreenState extends State<ProviderTodayScreen> {
  static const _dowAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dowEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadTherapistHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final now = DateTime.now();
    final requests = app.pendingRequests.where((r) => app.pendingRequestKeys.contains(r.key)).toList();
    final visits = app.todayVisits;
    final name = firstNameOf(app.myProfile?.name.pick(app.lang) ?? app.userName ?? '');

    final minutes = visits.fold<int>(0, (sum, v) => sum + v.durationMinutes);
    final hours = minutes / 60;
    final collected = visits
        .where((v) => v.rawStatus == 'DONE')
        .fold<int>(0, (sum, v) => sum + v.fee + v.transportFee + v.carriedLateFees);
    // The next visit is the first one still ahead that hasn't started.
    final nextIndex = visits.indexWhere((v) => v.rawStatus == 'CONFIRMED');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: app.loadTherapistHome,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ar ? _dowAr[now.weekday - 1] : _dowEn[now.weekday - 1]} ${dayMonth(now, ar)}',
                          style: TextStyle(fontSize: 14, color: k.ink2),
                        ),
                        Text(
                          now.hour < 12 ? t.greetMorningName(name) : t.greetEveningName(name),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                  KIconButton(
                    icon: TablerIcons.bell,
                    tooltip: t.notifications,
                    round: true,
                    badge: app.unreadNotificationCount > 0,
                    onPressed: () => context.push('/provider/notifications'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (app.suspendedAt != null) ...[
                _SuspendedNotice(reason: app.suspendReason),
                const SizedBox(height: 16),
              ],
              _AvailabilityCard(app: app),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: k.line))),
                child: IntrinsicHeight(
                  child: Row(
                    children: [
                      _Figure(value: '${visits.length}', label: t.figVisits),
                      VerticalDivider(color: k.line, width: 1),
                      _Figure(value: hours == hours.roundToDouble() ? hours.toStringAsFixed(0) : hours.toStringAsFixed(1), label: t.figHours),
                      VerticalDivider(color: k.line, width: 1),
                      _Figure(value: '$collected', unit: currency(ar), label: t.figCollected),
                    ],
                  ),
                ),
              ),
              if (requests.isNotEmpty) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    Text(t.newRequests, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
                    const SizedBox(width: 8),
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: k.clay, shape: BoxShape.circle),
                      child: Text('${requests.length}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: k.surface)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final r in requests) ...[
                  _RequestCard(r: r),
                  const SizedBox(height: 12),
                ],
              ],
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Text(t.todaySchedule, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink))),
                  TextButton(onPressed: () => context.go('/provider/schedule'), child: Text(t.providerWeek)),
                ],
              ),
              if (visits.isEmpty && app.todayLoading && !app.todayLoaded)
                for (var i = 0; i < 3; i++) const Padding(padding: EdgeInsets.only(bottom: 8), child: KSkeleton(height: 56))
              else if (visits.isEmpty)
                KEmptyState(
                  icon: TablerIcons.calendar,
                  title: t.noVisitsToday,
                  body: app.avail ? t.noVisitsOn : t.noVisitsPaused,
                  actionLabel: app.avail ? null : t.startAccepting,
                  onAction: app.toggleAvailability,
                )
              else
                for (var i = 0; i < visits.length; i++)
                  _VisitRow(
                    visit: visits[i],
                    next: i == nextIndex,
                    onTap: () {
                      app.openVisit(i);
                      context.push('/provider/visit');
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown while an admin has suspended the therapist's account.
class _SuspendedNotice extends StatelessWidget {
  const _SuspendedNotice({this.reason});

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final why = reason?.trim() ?? '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: k.error.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: k.error.withValues(alpha: .35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(TablerIcons.lock, size: 20, color: k.error),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'حسابك موقوف مؤقتاً' : 'Your account is suspended',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink),
                ),
                const SizedBox(height: 4),
                Text(
                  ar
                      ? 'ملفك مخفي عن المرضى ولن تصلك طلبات جديدة. يمكنك إكمال زياراتك المحجوزة وتسوية مستحقاتك. تواصل مع الدعم للتفاصيل.'
                      : "Your profile is hidden from patients and you won't get new requests. You can still finish booked visits and settle what you owe. Contact support for details.",
                  style: TextStyle(fontSize: 13, color: k.ink2, height: 1.6),
                ),
                if (why.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    ar ? 'السبب: $why' : 'Reason: $why',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.ink, height: 1.5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvailabilityCard extends StatelessWidget {
  const _AvailabilityCard({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final area = app.myProfile?.area.pick(app.lang) ?? '';
    return KCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.avail ? t.acceptingRequests : t.notAccepting, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                    if (area.isNotEmpty) Text(area, style: TextStyle(fontSize: 14, color: k.ink2)),
                  ],
                ),
              ),
              Semantics(
                label: t.acceptingRequests,
                child: Switch(value: app.avail, onChanged: (_) => app.toggleAvailability()),
              ),
            ],
          ),
          if (!app.avail) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(KRadius.md)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(TablerIcons.info_circle, size: 18, color: k.ink2),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t.pausedNote, style: TextStyle(fontSize: 14, color: k.ink, height: 1.5))),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.value, required this.label, this.unit});

  final String value;
  final String label;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: k.ink)),
                  if (unit != null) TextSpan(text: ' $unit', style: TextStyle(fontSize: 13, color: k.ink2)),
                ],
              ),
            ),
            Text(label, style: TextStyle(fontSize: 13, color: k.ink2)),
          ],
        ),
      ),
    );
  }
}

/// A new request: a 3px warning countdown bar on top, the patient,
/// condition and area, a countdown badge, time / type / fee, and decline
/// (1 part) and accept (2 parts).
class _RequestCard extends StatefulWidget {
  const _RequestCard({required this.r});

  final VisitRequest r;

  @override
  State<_RequestCard> createState() => _RequestCardState();
}

class _RequestCardState extends State<_RequestCard> {
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.r.expiresAt != null) {
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _respond(bool accept) async {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final t = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final ok = accept ? await app.acceptRequest(widget.r.key) : await app.declineRequest(widget.r.key);
    if (ok) app.showToast(accept ? t.providerTAccept : t.providerTDecline);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final r = widget.r;
    final left = r.expiresAt?.difference(DateTime.now());
    final expired = left != null && left.isNegative;
    final fraction = left == null ? null : (left.inMilliseconds / _requestWindow.inMilliseconds).clamp(0.0, 1.0);
    final area = ar ? r.areaAr : r.areaEn;
    final meta = [ar ? r.conditionAr : r.conditionEn, if (area.isNotEmpty) area].join(' · ');
    final at = r.scheduledAt;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fraction != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(widthFactor: fraction, child: Container(height: 3, color: k.warning)),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ar ? r.nameAr : r.nameEn, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                          Text(meta, style: TextStyle(fontSize: 14, color: k.ink2)),
                        ],
                      ),
                    ),
                    if (left != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: k.warningSoft, borderRadius: BorderRadius.circular(KRadius.sm)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              expired
                                  ? t.requestExpired
                                  : '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.warningInk, fontFeatures: const [FontFeature.tabularFigures()]),
                            ),
                            const SizedBox(width: 4),
                            Icon(TablerIcons.hourglass, size: 14, color: k.warningInk),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    if (at != null) _Meta(icon: TablerIcons.clock, text: '${relativeDay(at, ar)} ${clockTime(at, ar)}'),
                    _Meta(icon: r.online ? TablerIcons.video : TablerIcons.home, text: r.online ? t.onlineShort : t.homeShort),
                    _Meta(icon: TablerIcons.cash, text: '${r.fee} ${currency(ar)}', strong: true),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: _busy || expired ? null : () => _respond(false),
                        child: Text(t.decline),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        onPressed: _busy || expired ? null : () => _respond(true),
                        child: Text(t.accept),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: k.ink2),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 14, fontWeight: strong ? FontWeight.w600 : FontWeight.w400, color: k.ink)),
      ],
    );
  }
}

/// A schedule row: time, patient and area, and the visit's status chip.
class _VisitRow extends StatelessWidget {
  const _VisitRow({required this.visit, required this.next, required this.onTap});

  final Visit visit;
  final bool next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final v = visit;
    final done = v.rawStatus == 'DONE';
    final at = v.scheduledAt;
    final area = ar ? v.areaAr : v.areaEn;

    final Widget chip = switch (v.rawStatus) {
      'DONE' => KStatusChip(stage: VisitStage.completed, label: t.stDone),
      'EN_ROUTE' => KStatusChip(stage: VisitStage.onTheWay, label: t.stOnWay),
      'ARRIVED' => KStatusChip(stage: VisitStage.arrived, label: t.stArrived),
      'IN_SESSION' => KStatusChip(stage: VisitStage.inSession, label: t.stInSession),
      _ when next => Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: k.accentSoft, borderRadius: BorderRadius.circular(KRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(kForwardArrow(context), size: 15, color: k.accentStrong),
              const SizedBox(width: 6),
              Text(t.stNext, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.accentStrong)),
            ],
          ),
        ),
      _ => Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(KRadius.pill), border: Border.all(color: k.lineStrong)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(TablerIcons.check, size: 15, color: k.ink),
              const SizedBox(width: 6),
              Text(t.stConfirmed, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: k.ink)),
            ],
          ),
        ),
    };

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(
                at == null ? (ar ? v.timeAr : v.timeEn) : clockTime(at, ar).split(' ').first,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: done ? k.ink3 : k.ink),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ar ? v.nameAr : v.nameEn, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: done ? k.ink2 : k.ink)),
                  if (area.isNotEmpty) Text(area, style: TextStyle(fontSize: 13, color: k.ink2)),
                ],
              ),
            ),
            chip,
          ],
        ),
      ),
    );
  }
}
