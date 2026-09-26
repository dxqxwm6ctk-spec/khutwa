import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "earnings" tab: month total + bar chart, stats,
/// payout card, and recent payments list. Ported from khutwa_provider's
/// screens/earnings_screen.dart.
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
    final arabic = app.isArabic;
    final summary = app.earningsSummary ?? const {};
    int n(String k) => (summary[k] as num?)?.round() ?? 0;
    // Patients pay in cash, so the headline is what the therapist keeps
    // after Khutwa's commission.
    final total = n('netThisMonth');
    final sessions = n('sessionsThisMonth');
    final collected = n('collectedThisMonth');
    final commission = n('commissionThisMonth');
    final owed = n('owedToPlatform');
    final weekly = [
      for (final v in (summary['weekly'] as List<dynamic>? ?? List.filled(6, 0))) (v as num).toInt(),
    ];
    final maxWeek = weekly.fold<int>(0, (m, v) => v > m ? v : m);
    final barValues = [for (final v in weekly) maxWeek == 0 ? 0.0 : v / maxWeek * 100];
    final barLabels = [
      for (var i = 0; i < weekly.length; i++)
        i == weekly.length - 1 ? t.providerThisWeek : t.providerWeeksAgo(weekly.length - 1 - i),
    ];
    final payments = app.earningsList;
    String date(DateTime? d) => d == null ? '' : '${d.day}/${d.month}';

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.loadEarnings,
        color: KColors.teal,
        child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Text(t.providerEarnings, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [KColors.ink, KColors.tealNearBlack]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(arabic ? 'صافي هذا الشهر بعد العمولة' : 'This month, after commission', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                        const SizedBox(height: 16),
                        Text(t.providerMoneyJod(total), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: KColors.bg, height: 1)),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 74,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < barValues.length; i++) ...[
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      FractionallySizedBox(
                                        widthFactor: 1,
                                        child: Container(
                                          height: 54 * (barValues[i] / 100),
                                          decoration: BoxDecoration(
                                            color: i == barValues.length - 1 ? KColors.orangeSoft : Colors.white.withValues(alpha: 0.28),
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(barLabels[i], style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.5))),
                                    ],
                                  ),
                                ),
                                if (i < barValues.length - 1) const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(child: _EarnStat(value: '$sessions', label: t.providerEarnSessions)),
                      const SizedBox(width: 10),
                      Expanded(child: _EarnStat(value: t.providerMoneyJod(collected), label: arabic ? 'حصّلتها نقداً' : 'Collected in cash')),
                      const SizedBox(width: 10),
                      Expanded(child: _EarnStat(value: t.providerMoneyJod(commission), label: arabic ? 'عمولة خطوة' : 'Khutwa commission')),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: owed > 0 ? KColors.orangeTint : KColors.tealTint,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: owed > 0 ? KColors.orangeBorder : KColors.tealTintBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(arabic ? 'المستحق لخطوة' : 'Owed to Khutwa',
                            style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: owed > 0 ? KColors.orange : KColors.teal)),
                        const SizedBox(height: 6),
                        Text(t.providerMoneyJod(owed),
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: owed > 0 ? KColors.orange : KColors.teal)),
                        const SizedBox(height: 4),
                        Text(
                          owed > 0
                              ? (arabic
                                  ? 'عمولة ${n('owedCount')} جلسة. سلّمها لفريق خطوة وسيتم تسجيل الاستلام.'
                                  : 'Commission on ${n('owedCount')} sessions. Hand it to the Khutwa team and they will record it.')
                              : (arabic ? 'لا يوجد مستحق حالياً' : 'Nothing owed right now'),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Color(0xFF3D5B56), height: 1.55),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(t.providerRecentPayments, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  if (payments.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: app.earningsLoading
                            ? const CircularProgressIndicator(color: KColors.teal)
                            : Text(t.providerNoPayments, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                      ),
                    )
                  else
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                    child: Column(
                      children: [
                        for (var i = 0; i < payments.length; i++)
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: i < payments.length - 1 ? KColors.cardBorderSoft : Colors.transparent)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(payments[i].patientName, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 3),
                                      Text(
                                        arabic
                                            ? '${date(payments[i].date)} — عمولة ${payments[i].commission} د.أ (${payments[i].pct}٪)'
                                            : '${date(payments[i].date)} — commission ${payments[i].commission} JOD (${payments[i].pct}%)',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.providerMoneyJod(payments[i].collected), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: KColors.ink)),
                                    const SizedBox(height: 3),
                                    Text(
                                      payments[i].settled
                                          ? (arabic ? 'العمولة مدفوعة' : 'Commission paid')
                                          : (arabic ? 'العمولة مستحقة' : 'Commission due'),
                                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: payments[i].settled ? KColors.success : KColors.orange),
                                    ),
                                  ],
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
          ],
        ),
      ),
      ),
    );
  }
}

class _EarnStat extends StatelessWidget {
  final String value;
  final String label;
  const _EarnStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: KColors.cardBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: KColors.teal)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: KColors.muted, height: 1.45)),
        ],
      ),
    );
  }
}
