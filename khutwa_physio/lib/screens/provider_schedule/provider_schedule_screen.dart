import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/agenda_entry.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "schedule" tab: a horizontal week strip and the
/// day's agenda (visits, open slots, blocked time). Ported from
/// khutwa_provider's screens/schedule_screen.dart. The strip covers the next
/// seven days starting today; the agenda lists that day's booked visits.
class ProviderScheduleScreen extends StatefulWidget {
  const ProviderScheduleScreen({super.key});

  @override
  State<ProviderScheduleScreen> createState() => _ProviderScheduleScreenState();
}

class _ProviderScheduleScreenState extends State<ProviderScheduleScreen> {
  static const _dowAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadWeekAgenda();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final start = app.weekStart;
    final days = [
      for (var i = 0; i < AppState.weekLength; i++) DateTime(start.year, start.month, start.day + i),
    ];
    final dayVisits = app.weekVisits[app.selectedDay] ?? const <Visit>[];
    final dayBlocks = app.weekBlocks[app.selectedDay] ?? const <(String, DateTime, DateTime)>[];
    // Visits and blocked periods, in time order; blocks carry their id so
    // they can be removed by tapping.
    final entries = <(DateTime, AgendaEntry, String?)>[
      for (final v in dayVisits) (v.scheduledAt ?? DateTime(0), _entryFor(v), null),
      for (final b in dayBlocks) (b.$2, _blockEntry(b.$2, b.$3, arabic), b.$1),
    ]..sort((x, y) => x.$1.compareTo(y.$1));
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.loadWeekAgenda,
        color: KColors.teal,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(t.providerSchedule, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => _blockTime(context, app, days[app.selectedDay]),
                    child: Text(t.providerBlockTime, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: KColors.teal)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final d = days[i];
                  final hasVisit = app.weekVisits[i]?.isNotEmpty ?? false;
                  final selected = app.selectedDay == i;
                  return InkWell(
                    onTap: () => app.setDay(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: selected ? KColors.tealTint : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(arabic ? _dowAr[d.weekday - 1] : _dowEn[d.weekday - 1],
                              style: TextStyle(fontSize: 11, color: selected ? const Color(0xFF3D5B56) : KColors.mutedFaint)),
                          const SizedBox(height: 5),
                          Text('${d.day}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: selected ? KColors.teal : KColors.ink)),
                          const SizedBox(height: 5),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: selected ? KColors.teal : (hasVisit ? const Color(0xFFDDD4C6) : Colors.transparent),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  if (entries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: app.weekLoading && app.weekVisits.isEmpty
                          ? const CircularProgressIndicator(color: KColors.teal)
                          : Text(t.providerNoVisitsDay,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                    ),
                  for (final (_, a, blockId) in entries)
                    GestureDetector(
                      onTap: blockId == null ? null : () => _confirmUnblock(context, app, blockId),
                      child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 52,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(arabic ? a.timeAr : a.timeEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: KColors.mutedFaint)),
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              constraints: BoxConstraints(minHeight: a.isVisit ? 62 : 44),
                              padding: EdgeInsets.all(a.isVisit ? 13 : 12),
                              decoration: BoxDecoration(
                                color: a.isVisit ? Colors.white : (a.isBlocked ? const Color(0xFFF1EDE5) : Colors.transparent),
                                borderRadius: BorderRadius.circular(18),
                                border: a.isVisit
                                    ? Border.all(color: KColors.cardBorder)
                                    : (a.isBlocked
                                        ? Border.all(color: const Color(0xFFE5DDD0))
                                        : Border.all(color: KColors.trackOff, width: 1.5, style: BorderStyle.solid)),
                              ),
                              child: Row(
                                children: [
                                  if (a.isVisit) ...[
                                    Container(
                                      width: 36,
                                      height: 36,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                                      child: Text(arabic ? a.initialsAr : a.initialsEn,
                                          style: const TextStyle(color: KColors.teal, fontSize: 12, fontWeight: FontWeight.w600)),
                                    ),
                                    const SizedBox(width: 11),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          arabic ? a.titleAr : a.titleEn,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: a.isVisit ? FontWeight.w600 : FontWeight.w500,
                                            color: a.isVisit ? KColors.ink : (a.isBlocked ? KColors.mutedFaint : KColors.muted),
                                          ),
                                        ),
                                        if (a.isVisit) ...[
                                          const SizedBox(height: 3),
                                          Text(arabic ? a.metaAr : a.metaEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  static String _hm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  AgendaEntry _blockEntry(DateTime start, DateTime end, bool arabic) => AgendaEntry(
        timeAr: _hm(start),
        timeEn: _hm(start),
        isVisit: false,
        isBlocked: true,
        titleAr: 'وقت محجوب ${_hm(start)}–${_hm(end)} (اضغط للإلغاء)',
        titleEn: 'Blocked ${_hm(start)}–${_hm(end)} (tap to remove)',
      );

  Future<void> _confirmUnblock(BuildContext context, AppState app, String id) async {
    final ar = app.isArabic;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'إلغاء حجب هذا الوقت؟' : 'Remove this blocked time?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'تراجع' : 'Keep')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ar ? 'إلغاء الحجب' : 'Remove')),
        ],
      ),
    );
    if (ok == true) await app.removeBlock(id);
  }

  /// Picks a period on [day] (whole day or from/to hours) and blocks it.
  Future<void> _blockTime(BuildContext context, AppState app, DateTime day) async {
    final ar = app.isArabic;
    var from = 9;
    var to = 12;
    var wholeDay = false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${ar ? "حجب وقت" : "Block time"} — ${day.day}/${day.month}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(ar ? 'لن يتمكن المرضى من الحجز في هذا الوقت' : "Patients won't be able to book this time",
                    style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: wholeDay,
                  onChanged: (v) => setSheet(() => wholeDay = v),
                  title: Text(ar ? 'اليوم كاملاً' : 'Whole day'),
                ),
                if (!wholeDay)
                  Row(
                    children: [
                      Text(ar ? 'من' : 'From'),
                      const SizedBox(width: 10),
                      DropdownButton<int>(
                        value: from,
                        items: [for (var h = 6; h < 23; h++) DropdownMenuItem(value: h, child: Text('$h:00'))],
                        onChanged: (v) => setSheet(() {
                          from = v!;
                          if (to <= from) to = from + 1;
                        }),
                      ),
                      const SizedBox(width: 20),
                      Text(ar ? 'إلى' : 'To'),
                      const SizedBox(width: 10),
                      DropdownButton<int>(
                        value: to,
                        items: [for (var h = from + 1; h <= 24; h++) DropdownMenuItem(value: h, child: Text('$h:00'))],
                        onChanged: (v) => setSheet(() => to = v!),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: Text(ar ? 'حجب' : 'Block'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (ok != true) return;
    final start = wholeDay ? DateTime(day.year, day.month, day.day) : DateTime(day.year, day.month, day.day, from);
    final end = wholeDay ? DateTime(day.year, day.month, day.day + 1) : DateTime(day.year, day.month, day.day, to);
    if (await app.addBlock(start, end)) app.showToast(ar ? 'تم حجب الوقت' : 'Time blocked');
  }

  AgendaEntry _entryFor(Visit v) => AgendaEntry(
        timeAr: v.timeAr,
        timeEn: v.timeEn,
        isVisit: true,
        titleAr: v.nameAr,
        titleEn: v.nameEn,
        metaAr: [v.conditionAr, v.areaAr, v.durAr].where((x) => x.isNotEmpty).join(' — '),
        metaEn: [v.conditionEn, v.areaEn, v.durEn].where((x) => x.isNotEmpty).join(' — '),
        initialsAr: v.initialsAr,
        initialsEn: v.initialsEn,
      );
}
