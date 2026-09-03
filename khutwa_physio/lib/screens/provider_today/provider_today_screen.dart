import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../models/visit_request.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "today" tab: availability toggle, incoming
/// requests, today's visit list, and a schedule-gap promo card. Ported from
/// khutwa_provider's screens/today_screen.dart, adapted to read AppState via
/// pv.Provider.of and copy via AppLocalizations instead of constructor
/// injection.
class ProviderTodayScreen extends StatelessWidget {
  const ProviderTodayScreen({super.key});

  Color _tagBg(VisitStatus s) => switch (s) {
        VisitStatus.enRoute => KColors.orangeTint,
        VisitStatus.done => KColors.successTint,
        _ => KColors.tealTint,
      };

  Color _tagFg(VisitStatus s) => switch (s) {
        VisitStatus.enRoute => KColors.orange,
        VisitStatus.done => KColors.success,
        _ => KColors.teal,
      };

  String _statusLabel(AppLocalizations t, VisitStatus s) => switch (s) {
        VisitStatus.enRoute => t.providerStEnRoute,
        VisitStatus.next => t.providerStNext,
        VisitStatus.done => t.providerStDone,
        VisitStatus.confirmed => t.providerStNext,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final requests = MockData.providerRequests.where((r) => app.pendingRequestKeys.contains(r.key)).toList();
    final hasRequests = app.avail && requests.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(app: app, t: t),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasRequests) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.providerNewRequests, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: KColors.orangeTint, borderRadius: BorderRadius.circular(99)),
                        child: Text('${requests.length}',
                            style: const TextStyle(color: KColors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final r in requests) ...[
                    _RequestCard(r: r, app: app, t: t),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t.providerTodaySchedule, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    TextButton(
                      onPressed: () => context.go('/provider/schedule'),
                      child: Text(t.providerWeek, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: KColors.teal)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < MockData.todayVisits.length; i++) ...[
                  _VisitRow(
                    visit: MockData.todayVisits[i],
                    arabic: app.isArabic,
                    tagBg: _tagBg(MockData.todayVisits[i].status),
                    tagFg: _tagFg(MockData.todayVisits[i].status),
                    statusLabel: _statusLabel(t, MockData.todayVisits[i].status),
                    onTap: () {
                      app.openVisit(i);
                      context.push('/provider/visit');
                    },
                  ),
                  const SizedBox(height: 11),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: KColors.tealTint,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: KColors.tealTintBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: KColors.teal, borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.add, color: KColors.bg, size: 19),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.providerGapTitle, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: KColors.teal)),
                            const SizedBox(height: 3),
                            Text(t.providerGapSub, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Color(0xFF3D5B56))),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => app.showToast(t.providerTGap),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KColors.teal,
                          foregroundColor: KColors.bg,
                          elevation: 0,
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(t.providerOpen, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final AppState app;
  final AppLocalizations t;
  const _Header({required this.app, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(22, 14 + MediaQuery.of(context).padding.top, 22, 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [KColors.ink, KColors.tealNearBlack]),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                ),
                child: Text(t.providerMeInitials, style: const TextStyle(color: KColors.bg, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.providerGreeting, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                    const SizedBox(height: 3),
                    Text(t.providerMeName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: KColors.bg)),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.push('/provider/notifications'),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.notifications_outlined, color: KColors.bg, size: 18),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: KColors.orange, shape: BoxShape.circle),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(app.avail ? t.providerAvailOn : t.providerAvailOff,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: app.avail ? const Color(0xFF9FE0C7) : Colors.white.withValues(alpha: 0.75))),
                      const SizedBox(height: 4),
                      Text(app.avail ? t.providerAvailOnMeta : t.providerAvailOffMeta,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: app.toggleAvailability,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 54,
                    height: 32,
                    padding: const EdgeInsets.all(3),
                    alignment: app.avail ? Alignment.centerLeft : Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: app.avail ? KColors.success : Colors.white.withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Builder(builder: (context) {
            final totalMinutes = MockData.todayVisits.fold<int>(0, (sum, v) => sum + v.durationMinutes);
            final hours = totalMinutes / 60;
            final hoursLabel = hours == hours.roundToDouble() ? hours.toStringAsFixed(0) : hours.toStringAsFixed(2);
            final earnedToday = MockData.todayVisits
                .where((v) => v.status == VisitStatus.done)
                .fold<int>(0, (sum, v) => sum + v.fee);
            return Row(
              children: [
                _StatCard(value: '${MockData.todayVisits.length}', label: t.providerStatVisits, color: KColors.bg),
                const SizedBox(width: 9),
                _StatCard(value: hoursLabel, label: t.providerStatHours, color: KColors.bg),
                const SizedBox(width: 9),
                _StatCard(value: t.providerMoneyJod(earnedToday), label: t.providerStatToday, color: KColors.orangeSoft),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatCard({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: color)),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.6))),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final VisitRequest r;
  final AppState app;
  final AppLocalizations t;
  const _RequestCard({required this.r, required this.app, required this.t});

  @override
  Widget build(BuildContext context) {
    final arabic = app.isArabic;
    final name = arabic ? r.nameAr : r.nameEn;
    final condition = arabic ? r.conditionAr : r.conditionEn;
    final initials = arabic ? r.initialsAr : r.initialsEn;
    final when = arabic ? r.whenAr : r.whenEn;
    final where = arabic ? r.whereAr : r.whereEn;
    final expires = arabic ? r.expiresAr : r.expiresEn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: KColors.orangeBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: KColors.orangeTint, borderRadius: BorderRadius.circular(15)),
                child: Text(initials, style: const TextStyle(color: KColors.orange, fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(condition, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t.providerMoneyJod(r.fee), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: KColors.teal)),
                  const SizedBox(height: 3),
                  Text(expires, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(99)),
                child: Text(when, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4F6663))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(99)),
                child: Text(where, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: KColors.muted)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: KColors.cardBorderSoft))),
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          app.acceptRequest(r.key);
                          app.showToast(t.providerTAccept);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KColors.teal,
                          foregroundColor: KColors.bg,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(t.providerAccept, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          app.declineRequest(r.key);
                          app.showToast(t.providerTDecline);
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: KColors.bg,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: KColors.cardBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(t.providerDecline, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitRow extends StatelessWidget {
  final Visit visit;
  final bool arabic;
  final Color tagBg;
  final Color tagFg;
  final String statusLabel;
  final VoidCallback onTap;

  const _VisitRow({
    required this.visit,
    required this.arabic,
    required this.tagBg,
    required this.tagFg,
    required this.statusLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final live = visit.status == VisitStatus.enRoute;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: live ? KColors.orange : KColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Column(
                children: [
                  Text(arabic ? visit.timeAr : visit.timeEn,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: live ? KColors.orange : KColors.ink)),
                  const SizedBox(height: 3),
                  Text(arabic ? visit.durAr : visit.durEn, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                ],
              ),
            ),
            Container(width: 1, height: 44, color: live ? KColors.orangeBorder : KColors.cardBorderSoft, margin: const EdgeInsets.symmetric(horizontal: 13)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(arabic ? visit.nameAr : visit.nameEn, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(arabic ? visit.conditionAr : visit.conditionEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: KColors.mutedFaint),
                      const SizedBox(width: 6),
                      Text(arabic ? visit.areaAr : visit.areaEn, style: const TextStyle(fontSize: 11.5, color: KColors.mutedFaint)),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(99)),
              child: Text(statusLabel, style: TextStyle(color: tagFg, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
