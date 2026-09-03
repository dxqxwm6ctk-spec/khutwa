import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "earnings" tab: month total + bar chart, stats,
/// payout card, and recent payments list. Ported from khutwa_provider's
/// screens/earnings_screen.dart.
class ProviderEarningsScreen extends StatelessWidget {
  const ProviderEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final barLabels = arabic ? MockData.providerBarLabelsAr : MockData.providerBarLabelsEn;

    return SafeArea(
      child: SingleChildScrollView(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.providerThisMonth, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                              child: Text(t.providerGrowth, style: const TextStyle(color: KColors.bg, fontSize: 11.5, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(t.providerMoneyJod(742), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: KColors.bg, height: 1)),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 74,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < MockData.providerBarValues.length; i++) ...[
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      FractionallySizedBox(
                                        widthFactor: 1,
                                        child: Container(
                                          height: 54 * (MockData.providerBarValues[i] / 100),
                                          decoration: BoxDecoration(
                                            color: i == MockData.providerBarValues.length - 1 ? KColors.orangeSoft : Colors.white.withValues(alpha: 0.28),
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(barLabels[i], style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.5))),
                                    ],
                                  ),
                                ),
                                if (i < MockData.providerBarValues.length - 1) const SizedBox(width: 6),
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
                      Expanded(child: _EarnStat(value: '31', label: t.providerEarnSessions)),
                      const SizedBox(width: 10),
                      Expanded(child: _EarnStat(value: t.providerMoneyJod(24), label: t.providerEarnAvg)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.tealTintBorder)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(t.providerPayoutTitle, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: KColors.teal)),
                              const SizedBox(height: 4),
                              Text(t.providerPayoutSub, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Color(0xFF3D5B56), height: 1.55)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => app.showToast(t.providerTPayout),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: KColors.teal,
                            foregroundColor: KColors.bg,
                            elevation: 0,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                          ),
                          child: Text(t.providerWithdraw, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(t.providerRecentPayments, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                    child: Column(
                      children: [
                        for (var i = 0; i < MockData.providerPayments.length; i++)
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: i < MockData.providerPayments.length - 1 ? KColors.cardBorderSoft : Colors.transparent)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: MockData.providerPayments[i].isCash ? KColors.tealTint : KColors.orangeTint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    MockData.providerPayments[i].isCash ? (arabic ? 'ك' : 'C') : (arabic ? 'ب' : 'V'),
                                    style: TextStyle(
                                      color: MockData.providerPayments[i].isCash ? KColors.teal : KColors.orange,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(arabic ? MockData.providerPayments[i].nameAr : MockData.providerPayments[i].nameEn, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${MockData.providerPayments[i].isCash ? t.providerPaidCash : t.providerPaidCard} — ${arabic ? MockData.providerPayments[i].whenAr : MockData.providerPayments[i].whenEn}',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.providerMoneyJod(MockData.providerPayments[i].amount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: KColors.ink)),
                                    const SizedBox(height: 3),
                                    Text(
                                      MockData.providerPayments[i].settled ? t.providerSettled : t.providerPending,
                                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: MockData.providerPayments[i].settled ? KColors.success : KColors.orange),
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
