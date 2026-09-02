import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

class EarningsScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const EarningsScreen({super.key, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final arabic = appState.arabic;
    final barLabels = arabic ? MockData.barLabelsAr : MockData.barLabelsEn;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Text(t.earnings, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppColors.ink, AppColors.tealDark]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(t.thisMonth, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                              child: Text(t.growth, style: const TextStyle(color: AppColors.bgCream, fontSize: 11.5, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(t.money(742), style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w600, color: AppColors.bgCream, height: 1)),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 74,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (var i = 0; i < MockData.barValues.length; i++) ...[
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      FractionallySizedBox(
                                        widthFactor: 1,
                                        child: Container(
                                          height: 54 * (MockData.barValues[i] / 100),
                                          decoration: BoxDecoration(
                                            color: i == MockData.barValues.length - 1 ? AppColors.orangeSoft : Colors.white.withValues(alpha: 0.28),
                                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6), bottom: Radius.circular(3)),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(barLabels[i], style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.5))),
                                    ],
                                  ),
                                ),
                                if (i < MockData.barValues.length - 1) const SizedBox(width: 6),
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
                      Expanded(child: _EarnStat(value: '31', label: t.earnSessions)),
                      const SizedBox(width: 10),
                      Expanded(child: _EarnStat(value: t.money(24), label: t.earnAvg)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.tintBorder)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(t.payoutTitle, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: AppColors.teal)),
                              const SizedBox(height: 4),
                              Text(t.payoutSub, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Color(0xFF3D5B56), height: 1.55)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () => appState.showToast(t.tPayout),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.teal,
                            foregroundColor: AppColors.bgCream,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
                          ),
                          child: Text(t.withdraw, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(t.recentPayments, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.cardBorder)),
                    child: Column(
                      children: [
                        for (var i = 0; i < MockData.payments.length; i++)
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: i < MockData.payments.length - 1 ? AppColors.divider : Colors.transparent)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: MockData.payments[i].isCash ? AppColors.tint : AppColors.orangeTint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    MockData.payments[i].isCash ? (arabic ? 'ك' : 'C') : (arabic ? 'ب' : 'V'),
                                    style: TextStyle(
                                      color: MockData.payments[i].isCash ? AppColors.teal : AppColors.orange,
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
                                      Text(arabic ? MockData.payments[i].nameAr : MockData.payments[i].nameEn, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${MockData.payments[i].isCash ? t.paidCash : t.paidCard} — ${arabic ? MockData.payments[i].whenAr : MockData.payments[i].whenEn}',
                                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.money(MockData.payments[i].amount), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.ink)),
                                    const SizedBox(height: 3),
                                    Text(
                                      MockData.payments[i].settled ? t.settled : t.pending,
                                      style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: MockData.payments[i].settled ? AppColors.success : AppColors.orange),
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
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.cardBorder)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: AppColors.teal)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.muted, height: 1.45)),
        ],
      ),
    );
  }
}
