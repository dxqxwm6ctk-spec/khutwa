import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../models/visit.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class TodayScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const TodayScreen({super.key, required this.appState, required this.t});

  Color _tagBg(VisitStatus s) => switch (s) {
        VisitStatus.enRoute => AppColors.orangeTint,
        VisitStatus.done => const Color(0xFFEDF3EF),
        _ => AppColors.tint,
      };

  Color _tagFg(VisitStatus s) => switch (s) {
        VisitStatus.enRoute => AppColors.orange,
        VisitStatus.done => AppColors.success,
        _ => AppColors.teal,
      };

  String _statusLabel(VisitStatus s) => switch (s) {
        VisitStatus.enRoute => t.stEnRoute,
        VisitStatus.next => t.stNext,
        VisitStatus.done => t.stDone,
        VisitStatus.confirmed => t.stNext,
      };

  @override
  Widget build(BuildContext context) {
    final requests = MockData.requests.where((r) => appState.pendingRequestKeys.contains(r.key)).toList();
    final hasRequests = appState.avail && requests.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(appState: appState, t: t),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasRequests) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.newRequests, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppColors.orangeTint, borderRadius: BorderRadius.circular(99)),
                        child: Text('${requests.length}',
                            style: const TextStyle(color: AppColors.orange, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  for (final r in requests) ...[
                    _RequestCard(r: r, appState: appState, t: t),
                    const SizedBox(height: 12),
                  ],
                  const SizedBox(height: 12),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t.todaySchedule, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    TextButton(
                      onPressed: () => context.go('/schedule'),
                      child: Text(t.week, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AppColors.teal)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                for (var i = 0; i < MockData.todayVisits.length; i++) ...[
                  _VisitRow(
                    visit: MockData.todayVisits[i],
                    t: t,
                    arabic: appState.arabic,
                    tagBg: _tagBg(MockData.todayVisits[i].status),
                    tagFg: _tagFg(MockData.todayVisits[i].status),
                    statusLabel: _statusLabel(MockData.todayVisits[i].status),
                    onTap: () {
                      appState.openVisit(i);
                      context.push('/visit');
                    },
                  ),
                  const SizedBox(height: 11),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.tintBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.add, color: AppColors.bgCream, size: 19),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(t.gapTitle, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.teal)),
                            const SizedBox(height: 3),
                            Text(t.gapSub, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Color(0xFF3D5B56))),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => appState.showToast(t.tGap),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          foregroundColor: AppColors.bgCream,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Text(t.open, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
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
  final AppState appState;
  final Strings t;
  const _Header({required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.ink, AppColors.tealDark]),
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
                child: Text(t.meInitials, style: const TextStyle(color: AppColors.bgCream, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t.greeting, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                    const SizedBox(height: 3),
                    Text(t.meName, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: AppColors.bgCream)),
                  ],
                ),
              ),
              InkWell(
                onTap: () => context.push('/notifications'),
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
                      const Icon(Icons.notifications_outlined, color: AppColors.bgCream, size: 18),
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(color: AppColors.orange, shape: BoxShape.circle),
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
                      Text(appState.avail ? t.availOn : t.availOff,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: appState.avail ? const Color(0xFF9FE0C7) : Colors.white.withValues(alpha: 0.75))),
                      const SizedBox(height: 4),
                      Text(appState.avail ? t.availOnMeta : t.availOffMeta,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: appState.toggleAvailability,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 54,
                    height: 32,
                    padding: const EdgeInsets.all(3),
                    alignment: appState.avail ? Alignment.centerLeft : Alignment.centerRight,
                    decoration: BoxDecoration(
                      color: appState.avail ? AppColors.success : Colors.white.withValues(alpha: 0.24),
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
                _StatCard(value: '${MockData.todayVisits.length}', label: t.statVisits, color: AppColors.bgCream),
                const SizedBox(width: 9),
                _StatCard(value: hoursLabel, label: t.statHours, color: AppColors.bgCream),
                const SizedBox(width: 9),
                _StatCard(value: t.money(earnedToday), label: t.statToday, color: AppColors.orangeSoft),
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
  final dynamic r;
  final AppState appState;
  final Strings t;
  const _RequestCard({required this.r, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final name = appState.arabic ? r.nameAr : r.nameEn;
    final condition = appState.arabic ? r.conditionAr : r.conditionEn;
    final initials = appState.arabic ? r.initialsAr : r.initialsEn;
    final when = appState.arabic ? r.whenAr : r.whenEn;
    final where = appState.arabic ? r.whereAr : r.whereEn;
    final expires = appState.arabic ? r.expiresAr : r.expiresEn;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.orangeTintBorder, width: 1.5),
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
                decoration: BoxDecoration(color: AppColors.orangeTint, borderRadius: BorderRadius.circular(15)),
                child: Text(initials, style: const TextStyle(color: AppColors.orange, fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(condition, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.muted)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(t.money(r.fee as int), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.teal)),
                  const SizedBox(height: 3),
                  Text(expires, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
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
                decoration: BoxDecoration(color: AppColors.bgCream, borderRadius: BorderRadius.circular(99)),
                child: Text(when, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF4F6663))),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: AppColors.bgCream, borderRadius: BorderRadius.circular(99)),
                child: Text(where, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.muted)),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Container(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 44,
                      child: ElevatedButton(
                        onPressed: () {
                          appState.acceptRequest(r.key as int);
                          appState.showToast(t.tAccept);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.teal,
                          foregroundColor: AppColors.bgCream,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(t.accept, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () {
                          appState.declineRequest(r.key as int);
                          appState.showToast(t.tDecline);
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.bgCream,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: AppColors.cardBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(t.decline, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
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
  final Strings t;
  final bool arabic;
  final Color tagBg;
  final Color tagFg;
  final String statusLabel;
  final VoidCallback onTap;

  const _VisitRow({
    required this.visit,
    required this.t,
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
          border: Border.all(color: live ? AppColors.orange : AppColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 52,
              child: Column(
                children: [
                  Text(arabic ? visit.timeAr : visit.timeEn,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: live ? AppColors.orange : AppColors.ink)),
                  const SizedBox(height: 3),
                  Text(arabic ? visit.durAr : visit.durEn, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                ],
              ),
            ),
            Container(width: 1, height: 44, color: live ? AppColors.orangeTintBorder : AppColors.divider, margin: const EdgeInsets.symmetric(horizontal: 13)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(arabic ? visit.nameAr : visit.nameEn, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(arabic ? visit.conditionAr : visit.conditionEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.muted)),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 12, color: AppColors.mutedLight),
                      const SizedBox(width: 6),
                      Text(arabic ? visit.areaAr : visit.areaEn, style: const TextStyle(fontSize: 11.5, color: AppColors.mutedLight)),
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
