import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/visit.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/checklist_row.dart';
import '../../widgets/primary_button.dart';

/// Provider (therapist) post-session wrap-up: session summary, home-plan
/// checklist, and fee-collection method, then closes the visit. Ported from
/// khutwa_provider's screens/wrap_screen.dart, pushed at `/provider/wrap`.
class ProviderWrapScreen extends StatelessWidget {
  const ProviderWrapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final mm = app.secs ~/ 60;
    final exCount = app.protocolExercises.length;
    final plan = app.homePlanExercises;

    // Next still-open visit after this one (the current one is closed by
    // this screen, so skip it and anything already done).
    final visits = app.todayVisits;
    final current = app.currentVisit.appointmentId;
    final nextVisit = visits
        .where((v) => v.appointmentId != current && v.status != VisitStatus.done)
        .where((v) => v.scheduledAt != null && app.currentVisit.scheduledAt != null
            ? v.scheduledAt!.isAfter(app.currentVisit.scheduledAt!)
            : true)
        .firstOrNull;
    final nextLabel = nextVisit == null
        ? (arabic ? 'لا توجد زيارة تالية اليوم' : 'No further visits today')
        : '${arabic ? nextVisit.nameAr : nextVisit.nameEn} — ${arabic ? nextVisit.timeAr : nextVisit.timeEn}';

    final wrapRows = [
      (t.providerWrapDuration, arabic ? '$mm دقيقة' : '$mm minutes'),
      (t.providerWrapExercises, arabic ? '${app.doneExerciseIdx.length} من $exCount' : '${app.doneExerciseIdx.length} of $exCount'),
      (t.providerWrapPain, '${app.pain * 2} / 10'),
      (t.providerWrapNext, nextLabel),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 14),
              Column(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: KColors.orange, borderRadius: BorderRadius.circular(26)),
                    child: const Icon(Icons.check, color: KColors.orangeTint, size: 34),
                  ),
                  const SizedBox(height: 14),
                  Text(t.providerWrapTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(t.providerWrapSub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300, color: KColors.muted, height: 1.7)),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                child: Column(
                  children: [
                    for (final row in wrapRows) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(row.$1, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                          Text(row.$2, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: KColors.ink)),
                        ],
                      ),
                      if (row != wrapRows.last) const SizedBox(height: 11),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(t.providerHomePlan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (plan.isEmpty) ...[
                Text(t.providerNoExercises, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                const SizedBox(height: 9),
              ],
              for (var i = 0; i < plan.length; i++) ...[
                ChecklistRow(
                  boxSize: 22,
                  title: plan[i].title.pick(app.lang),
                  meta: plan[i].meta.pick(app.lang),
                  checked: app.planSelected.contains(i),
                  onTap: () => app.togglePlanItem(i),
                ),
                const SizedBox(height: 9),
              ],
              const SizedBox(height: 11),
              Text(t.providerCollect, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(child: _CollectOption(
                    selected: app.collectMethod == 'cash',
                    title: t.providerCollectCash,
                    meta: t.providerCollectCashMeta(app.currentVisit.fee),
                    onTap: () => app.setCollectMethod('cash'),
                  )),
                  const SizedBox(width: 9),
                  Expanded(child: _CollectOption(
                    selected: app.collectMethod == 'app',
                    title: t.providerCollectApp,
                    meta: t.providerCollectAppMeta,
                    onTap: () => app.setCollectMethod('app'),
                  )),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: t.providerSendPlan,
                onPressed: app.wrapUpSubmitting
                    ? null
                    : () async {
                        if (await app.submitWrapUp()) {
                          app.showToast(t.providerTWrap);
                          if (context.mounted) context.go('/provider/today');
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

class _CollectOption extends StatelessWidget {
  final bool selected;
  final String title;
  final String meta;
  final VoidCallback onTap;
  const _CollectOption({required this.selected, required this.title, required this.meta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? KColors.tealTint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? KColors.teal : KColors.ink)),
            const SizedBox(height: 4),
            Text(meta, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: selected ? const Color(0xFF3D5B56) : KColors.mutedFaint)),
          ],
        ),
      ),
    );
  }
}
