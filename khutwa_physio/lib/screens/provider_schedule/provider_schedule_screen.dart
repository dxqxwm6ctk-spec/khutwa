import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// The grid shows 8 am to 8 pm at 28 px per hour, and grows to fit any
/// visit that week that starts earlier or ends later.
const _firstHour = 8;
const _lastHour = 20;
const _hourHeight = 28.0;

/// 24 Schedule: a week navigator, a 7-column time grid (home visits filled,
/// online outlined, blocked time hatched), a legend, and the selected day's
/// list with "Block time". 24b: the block-time sheet and blocked days.
class ProviderScheduleScreen extends StatefulWidget {
  const ProviderScheduleScreen({super.key});

  @override
  State<ProviderScheduleScreen> createState() => _ProviderScheduleScreenState();
}

class _ProviderScheduleScreenState extends State<ProviderScheduleScreen> {
  static const _dowAr = ['إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];
  static const _dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _dowLongAr = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _dowLongEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadWeekAgenda();
    });
  }

  Future<void> _confirmUnblock(AppState app, String id) async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.removeBlockTitle),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(t.keep)),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ctx.k.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.remove),
          ),
        ],
      ),
    );
    if (ok == true) await app.removeBlock(id);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final start = app.weekStart;
    final days = [for (var i = 0; i < AppState.weekLength; i++) DateTime(start.year, start.month, start.day + i)];
    final today = DateTime.now();
    final sel = app.selectedDay.clamp(0, 6);
    final day = days[sel];
    final dayVisits = [...?app.weekVisits[sel]]..sort((a, b) => (a.scheduledAt ?? DateTime(0)).compareTo(b.scheduledAt ?? DateTime(0)));
    final dayBlocks = app.weekBlocks[sel] ?? const <(String, DateTime, DateTime)>[];
    final dayStart = DateTime(day.year, day.month, day.day);
    final wholeDayBlock = dayBlocks.where((b) => !b.$2.isAfter(dayStart) && !b.$3.isBefore(dayStart.add(const Duration(days: 1)))).firstOrNull;
    final nextIndex = dayVisits.indexWhere((v) => v.rawStatus == 'CONFIRMED' && (v.scheduledAt?.isAfter(today) ?? false));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: app.loadWeekAgenda,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 24),
            children: [
              Row(
                children: [
                  Expanded(child: Text(t.scheduleTitle, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28))),
                  IconButton(tooltip: t.prevWeek, onPressed: () => app.shiftWeek(-1), icon: Icon(kBackIcon(context), size: 22)),
                  Text('${dayMonth(days.first, ar)} – ${dayMonth(days.last, ar)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.ink)),
                  IconButton(tooltip: t.nextWeek, onPressed: () => app.shiftWeek(1), icon: Icon(kForwardIcon(context), size: 22)),
                ],
              ),
              const SizedBox(height: 8),
              // Day headers, aligned with the grid's columns.
              Row(
                children: [
                  const SizedBox(width: 28),
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == sel,
                        child: GestureDetector(
                          onTap: () => app.setDay(i),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: KMotion.state,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(color: i == sel ? k.ink : Colors.transparent, borderRadius: BorderRadius.circular(8)),
                            child: Column(
                              children: [
                                Text(
                                  (ar ? _dowAr : _dowEn)[days[i].weekday - 1],
                                  style: TextStyle(fontSize: 12, color: i == sel ? k.bg : k.ink2),
                                ),
                                Text(
                                  '${days[i].day}',
                                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: i == sel ? k.bg : k.ink),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _WeekGrid(days: days, visits: app.weekVisits, blocks: app.weekBlocks, onDay: app.setDay),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _Legend(color: k.accent, label: t.legendVisit),
                  _Legend(color: k.surface, border: k.accent, label: t.legendOnline),
                  _Legend(hatched: true, label: t.legendBlocked),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: k.line),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t.dayVisits('${(ar ? _dowLongAr : _dowLongEn)[day.weekday - 1]} ${day.day}', dayVisits.length),
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(44, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                    onPressed: () => showBlockTimeSheet(context, day: day, visits: dayVisits),
                    icon: const Icon(TablerIcons.ban, size: 18),
                    label: Text(t.blockTime),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final b in dayBlocks)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
                  child: CustomPaint(
                    painter: HatchPainter(color: k.lineStrong, background: k.surfaceSunken),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              b == wholeDayBlock ? t.blockedWholeDay : t.blockedRange(clockTime(b.$2, ar), clockTime(b.$3, ar)),
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: k.ink),
                            ),
                          ),
                          TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: k.error),
                            onPressed: () => _confirmUnblock(app, b.$1),
                            icon: const Icon(TablerIcons.trash, size: 16),
                            label: Text(t.remove),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (dayVisits.isEmpty)
                app.weekLoading && app.weekVisits.isEmpty
                    ? const KSkeleton(height: 56)
                    : KEmptyState(
                        icon: TablerIcons.calendar_off,
                        title: t.noVisitsThisDay,
                        body: wholeDayBlock != null ? t.patientsSeeNothing : t.patientsCanBook,
                      )
              else
                for (var i = 0; i < dayVisits.length; i++)
                  _DayRow(
                    visit: dayVisits[i],
                    next: i == nextIndex,
                    onTap: () {
                      final idx = app.todayVisits.indexWhere((v) => v.appointmentId == dayVisits[i].appointmentId);
                      if (idx >= 0) {
                        app.openVisit(idx);
                        context.push('/provider/visit');
                      }
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.days, required this.visits, required this.blocks, required this.onDay});

  final List<DateTime> days;
  final Map<int, List<Visit>> visits;
  final Map<int, List<(String, DateTime, DateTime)>> blocks;
  final ValueChanged<int> onDay;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    var firstHour = _firstHour, lastHour = _lastHour;
    for (final v in visits.values.expand((l) => l)) {
      final at = v.scheduledAt;
      if (at == null) continue;
      final end = at.hour + (at.minute + v.durationMinutes) / 60;
      if (at.hour < firstHour) firstHour = at.hour;
      if (end > lastHour) lastHour = end.ceil().clamp(_lastHour, 24);
    }
    final hours = lastHour - firstHour;
    final height = hours * _hourHeight;

    double top(DateTime at) => ((at.hour + at.minute / 60) - firstHour).clamp(0, hours) * _hourHeight;

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Stack(
              children: [
                for (var h = firstHour; h < lastHour; h++)
                  Positioned(
                    top: (h - firstHour) * _hourHeight - 1,
                    left: 0,
                    right: 0,
                    child: Text('${h % 12 == 0 ? 12 : h % 12}', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: k.ink3)),
                  ),
              ],
            ),
          ),
          for (var d = 0; d < 7; d++)
            Expanded(
              child: GestureDetector(
                onTap: () => onDay(d),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: k.line))),
                  child: Stack(
                    children: [
                      for (var h = 1; h < hours; h++)
                        Positioned(top: h * _hourHeight, left: 0, right: 0, child: Container(height: 1, color: k.line.withValues(alpha: .6))),
                      for (final b in blocks[d] ?? const <(String, DateTime, DateTime)>[])
                        Builder(builder: (context) {
                          final dayStart = DateTime(days[d].year, days[d].month, days[d].day);
                          final from = b.$2.isBefore(dayStart) ? dayStart : b.$2;
                          final dayEnd = dayStart.add(const Duration(days: 1));
                          final to = b.$3.isAfter(dayEnd) ? DateTime(dayStart.year, dayStart.month, dayStart.day, lastHour) : b.$3;
                          final y = top(from), h = (top(to) - y).clamp(8.0, height);
                          return Positioned(
                            top: y,
                            left: 0,
                            right: 0,
                            height: h,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: CustomPaint(painter: HatchPainter(color: k.lineStrong, background: k.surfaceSunken)),
                            ),
                          );
                        }),
                      for (final v in visits[d] ?? const <Visit>[])
                        if (v.scheduledAt != null)
                          Positioned(
                            top: top(v.scheduledAt!),
                            left: 0,
                            right: 0,
                            height: (v.durationMinutes / 60 * _hourHeight).clamp(20.0, height),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: v.online ? k.surface : k.accent,
                                borderRadius: BorderRadius.circular(4),
                                border: v.online ? Border.all(color: k.accent) : null,
                              ),
                              child: Text(
                                firstNameOf(Localizations.localeOf(context).languageCode == 'ar' ? v.nameAr : v.nameEn),
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: v.online ? k.accentStrong : k.onAccent),
                              ),
                            ),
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

/// Diagonal hatching for blocked time.
class HatchPainter extends CustomPainter {
  HatchPainter({required this.color, required this.background});

  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HatchPainter old) => old.color != color || old.background != background;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.label, this.color, this.border, this.hatched = false});

  final String label;
  final Color? color;
  final Color? border;
  final bool hatched;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox.square(
            dimension: 14,
            child: hatched
                ? CustomPaint(painter: HatchPainter(color: k.lineStrong, background: k.surfaceSunken))
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                      border: border == null ? null : Border.all(color: border!),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 13, color: k.ink2)),
      ],
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.visit, required this.next, required this.onTap});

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
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Text(at == null ? '' : clockTime(at, ar).split(' ').first, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: done ? k.ink3 : k.ink)),
            ),
            Expanded(
              child: Text(
                [ar ? v.nameAr : v.nameEn, ar ? v.areaAr : v.areaEn].where((x) => x.isNotEmpty).join(' · '),
                style: TextStyle(fontSize: 15, fontWeight: next ? FontWeight.w600 : FontWeight.w400, color: done ? k.ink2 : k.ink),
              ),
            ),
            if (done)
              Text(t.stDone, style: TextStyle(fontSize: 13, color: k.ink3))
            else if (next)
              Text(t.stNext, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: k.accentStrong)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// 24b: block time

/// Blocks the whole of [day] or a from/to range on it, warning when the range
/// overlaps a confirmed visit (which isn't cancelled).
Future<void> showBlockTimeSheet(BuildContext context, {required DateTime day, required List<Visit> visits}) async {
  final app = pv.Provider.of<AppState>(context, listen: false);
  final t = AppLocalizations.of(context)!;
  final ok = await showKSheet<bool>(context, builder: (_) => _BlockSheet(day: day, visits: visits));
  if (ok == true) app.showToast(t.timeBlocked);
}

class _BlockSheet extends StatefulWidget {
  const _BlockSheet({required this.day, required this.visits});

  final DateTime day;
  final List<Visit> visits;

  @override
  State<_BlockSheet> createState() => _BlockSheetState();
}

class _BlockSheetState extends State<_BlockSheet> {
  bool _wholeDay = false;
  TimeOfDay _from = const TimeOfDay(hour: 17, minute: 0);
  TimeOfDay _to = const TimeOfDay(hour: 20, minute: 0);
  bool _saving = false;

  DateTime _at(TimeOfDay t) => DateTime(widget.day.year, widget.day.month, widget.day.day, t.hour, t.minute);
  DateTime get _start => _wholeDay ? DateTime(widget.day.year, widget.day.month, widget.day.day) : _at(_from);
  DateTime get _end => _wholeDay ? DateTime(widget.day.year, widget.day.month, widget.day.day + 1) : _at(_to);

  Future<void> _pick(bool from) async {
    final picked = await showTimePicker(context: context, initialTime: from ? _from : _to);
    if (picked == null) return;
    setState(() => from ? _from = picked : _to = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context, listen: false);
    final k = context.k;
    final ar = app.isArabic;
    final valid = _end.isAfter(_start);
    final conflict = widget.visits.where((v) {
      final at = v.scheduledAt;
      if (at == null || v.rawStatus == 'DONE') return false;
      final end = at.add(Duration(minutes: v.durationMinutes));
      return at.isBefore(_end) && end.isAfter(_start);
    }).firstOrNull;

    Widget timeField(String label, TimeOfDay value, bool from) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
              const SizedBox(height: 6),
              Material(
                color: k.surface,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(KRadius.md), side: BorderSide(color: k.lineStrong)),
                child: InkWell(
                  borderRadius: BorderRadius.circular(KRadius.md),
                  onTap: () => _pick(from),
                  child: SizedBox(
                    height: 52,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(child: Text(clockTime(_at(value), ar), style: TextStyle(fontSize: 17, color: k.ink))),
                          Icon(TablerIcons.clock, size: 20, color: k.ink2),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

    return KSheet(
      title: t.blockTime,
      primary: KPrimaryButton(
        label: _wholeDay ? t.blockDay : t.blockRange(clockTime(_start, ar).split(' ').first, clockTime(_end, ar)),
        loading: _saving,
        onPressed: !valid
            ? null
            : () async {
                setState(() => _saving = true);
                final ok = await app.addBlock(_start, _end);
                if (!context.mounted) return;
                setState(() => _saving = false);
                if (ok) Navigator.of(context).pop(true);
              },
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(dayMonth(widget.day, ar), style: TextStyle(fontSize: 14, color: k.ink2)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text(t.wholeDay, style: TextStyle(fontSize: 16, color: k.ink))),
              Switch(value: _wholeDay, onChanged: (v) => setState(() => _wholeDay = v)),
            ],
          ),
          if (!_wholeDay) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                timeField(t.fromLabel, _from, true),
                const SizedBox(width: 10),
                timeField(t.toLabel, _to, false),
              ],
            ),
            if (!valid) ...[
              const SizedBox(height: 8),
              Text(t.endAfterStart, style: TextStyle(fontSize: 14, color: k.error)),
            ],
          ],
          if (conflict != null && conflict.scheduledAt != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: k.warningSoft, borderRadius: BorderRadius.circular(KRadius.md)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(TablerIcons.alert_triangle, size: 20, color: k.warningInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(t.blockConflict(clockTime(conflict.scheduledAt!, ar)), style: TextStyle(fontSize: 14, color: k.warningInk, height: 1.5)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
