import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 25 Earnings: this month's sessions and cash collected, Khutwa's
/// commission (due and this month) or 25b "nothing owed", a weekly bar
/// chart (neutral bars, the current week in accent), and recent payments.
/// The month chip opens a picker for the last 12 months; a past month shows
/// its own totals and visits (the owed balance is always current).
class ProviderEarningsScreen extends StatefulWidget {
  const ProviderEarningsScreen({super.key});

  @override
  State<ProviderEarningsScreen> createState() => _ProviderEarningsScreenState();
}

class _ProviderEarningsScreenState extends State<ProviderEarningsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pv.Provider.of<AppState>(context, listen: false).loadEarnings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final summary = app.earningsSummary ?? const {};
    num n(String key) => (summary[key] as num?) ?? 0;
    final weekly = [for (final v in (summary['weekly'] as List<dynamic>? ?? const [])) (v as num).toDouble()];
    final payments = app.earningsList;
    final owed = n('owedToPlatform');
    final pct = payments.isEmpty ? null : payments.first.pct;
    final now = DateTime.now();
    final current = app.earningsIsCurrentMonth;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: app.loadEarnings,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 24),
            children: [
              Row(
                children: [
                  Expanded(child: Text(t.earningsTitle, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontSize: 28))),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _pickMonth(context, app),
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: k.lineStrong)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(monthYear(app.earningsMonth, ar), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.ink)),
                            const SizedBox(width: 4),
                            Icon(TablerIcons.chevron_down, size: 16, color: k.ink2),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (summary.isEmpty && app.earningsLoading)
                const KSkeleton(height: 240)
              else ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: k.line))),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        _Big(value: '${n('sessionsThisMonth')}', label: t.sessionsLabel),
                        VerticalDivider(color: k.line, width: 1),
                        _Big(value: _thousands(n('collectedThisMonth')), unit: currency(ar), label: t.cashCollected),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (owed > 0)
                  KCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(t.khutwaCommission, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink))),
                            // When the oldest unpaid commission is due (an admin setting), or how much is late.
                            if (n('overdueAmount') > 0)
                              _Badge(label: t.commissionOverdue('${money(n('overdueAmount'))} ${currency(ar)}'), bg: k.errorSoft, fg: k.error)
                            else if (DateTime.tryParse(summary['nextDueAt'] as String? ?? '') case final due?)
                              _Badge(label: t.commissionDueOn(dayMonth(due.toLocal(), ar)), bg: k.warningSoft, fg: k.warning),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _Amount(label: t.commissionDue, value: '${money(owed)} ${currency(ar)}', strong: true)),
                            Expanded(child: _Amount(label: t.commissionThisMonth, value: '${money(n('commissionThisMonth'))} ${currency(ar)}')),
                          ],
                        ),
                        if (pct != null) ...[
                          const SizedBox(height: 10),
                          Text(t.commissionRate('$pct'), style: TextStyle(fontSize: 13, color: k.ink2, height: 1.5)),
                        ],
                      ],
                    ),
                  )
                else
                  KCard(
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: k.accentSoft, shape: BoxShape.circle),
                          child: Icon(TablerIcons.check, size: 22, color: k.accentStrong),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(t.nothingOwedTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                              Text(t.nothingOwedBody, style: TextStyle(fontSize: 14, color: k.ink2)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (current && weekly.any((w) => w > 0)) ...[
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: Text(t.weeklyNet, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink))),
                      Text(currency(ar), style: TextStyle(fontSize: 13, color: k.ink3)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _WeeklyBars(values: weekly, now: now),
                ],
                const SizedBox(height: 24),
                Text(
                  current ? t.recentPayments : t.monthPayments(monthYear(app.earningsMonth, ar)),
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink),
                ),
                const SizedBox(height: 4),
                if (payments.isEmpty)
                  current
                      ? KEmptyState(icon: TablerIcons.wallet, title: t.noPaymentsYet, body: t.noPaymentsBody)
                      : KEmptyState(icon: TablerIcons.wallet, title: t.noPaymentsInMonth, body: t.noPaymentsBody)
                else
                  for (final p in current ? payments.take(20) : payments)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.patientName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                                Text(
                                  [if (p.date != null) dayMonth(p.date!, ar), t.commissionShort(money(p.commission))].join(' · '),
                                  style: TextStyle(fontSize: 13, color: k.ink2),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(money(p.collected), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                              Text(
                                p.waived ? (ar ? 'معفاة' : 'Waived') : (p.settled ? t.statusPaid : t.statusDue),
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: p.settled || p.waived ? k.accentStrong : k.warning),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickMonth(BuildContext context, AppState app) async {
    final t = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final months = [for (var i = 0; i < 12; i++) DateTime(now.year, now.month - i)];
    final picked = await showKSheet<DateTime>(
      context,
      builder: (ctx) => KSheet(
        title: t.chooseMonth,
        child: Column(
          children: [
            for (final m in months)
              InkWell(
                onTap: () => Navigator.of(ctx).pop(m),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: ctx.k.line))),
                  child: Row(
                    children: [
                      Expanded(child: Text(monthYear(m, app.isArabic), style: TextStyle(fontSize: 16, color: ctx.k.ink))),
                      KRadioDot(selected: m.year == app.earningsMonth.year && m.month == app.earningsMonth.month),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked != null) app.setEarningsMonth(picked);
  }

  static String _thousands(num v) {
    final s = v.round().toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}

class _Big extends StatelessWidget {
  const _Big({required this.value, required this.label, this.unit});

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
                  TextSpan(text: value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600, color: k.ink)),
                  if (unit != null) TextSpan(text: ' $unit', style: TextStyle(fontSize: 13, color: k.ink2)),
                ],
              ),
            ),
            Text(label, style: TextStyle(fontSize: 14, color: k.ink2)),
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: k.ink2)),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: strong ? k.ink : k.ink2)),
      ],
    );
  }
}

/// Six rolling weeks of net earnings, oldest first: neutral bars with the
/// current week in accent, value labels above, dates below, no gridlines.
class _WeeklyBars extends StatelessWidget {
  const _WeeklyBars({required this.values, required this.now});

  final List<double> values;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final max = values.fold<double>(0, (m, v) => v > m ? v : m);
    const barArea = 110.0;
    return Semantics(
      label: values.map((v) => v.round()).join(', '),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: Column(
                children: [
                  Text(
                    '${values[i].round()}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: i == values.length - 1 ? k.accentStrong : k.ink2),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: max == 0 ? 2 : (values[i] / max * barArea).clamp(2, barArea),
                    decoration: BoxDecoration(
                      color: i == values.length - 1 ? k.accent : k.lineStrong,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    dayMonth(now.subtract(Duration(days: 7 * (values.length - 1 - i) + 6)), ar),
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: TextStyle(fontSize: 12, color: k.ink3),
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

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(KRadius.pill)),
        child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: fg)),
      );
}
