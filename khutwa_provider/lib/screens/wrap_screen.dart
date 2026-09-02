import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/checklist_row.dart';
import '../widgets/primary_button.dart';

class WrapScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const WrapScreen({super.key, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final arabic = appState.arabic;
    final mm = appState.secs ~/ 60;
    final exCount = MockData.exercises.length;

    final visits = MockData.todayVisits;
    final nextVisit = appState.visitIdx + 1 < visits.length ? visits[appState.visitIdx + 1] : null;
    final nextLabel = nextVisit == null
        ? (arabic ? 'لا توجد زيارة تالية اليوم' : 'No further visits today')
        : '${arabic ? nextVisit.nameAr : nextVisit.nameEn} — ${arabic ? nextVisit.timeAr : nextVisit.timeEn}';

    final wrapRows = [
      (t.wrapDuration, arabic ? '$mm دقيقة' : '$mm minutes'),
      (t.wrapExercises, arabic ? '${appState.doneExerciseIdx.length} من $exCount' : '${appState.doneExerciseIdx.length} of $exCount'),
      (t.wrapPain, '${appState.pain * 2} / 10'),
      (t.wrapNext, nextLabel),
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
                    decoration: BoxDecoration(color: AppColors.orange, borderRadius: BorderRadius.circular(26)),
                    child: const Icon(Icons.check, color: AppColors.orangeTint, size: 34),
                  ),
                  const SizedBox(height: 14),
                  Text(t.wrapTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  Text(t.wrapSub, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300, color: AppColors.muted, height: 1.7)),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.cardBorder)),
                child: Column(
                  children: [
                    for (final row in wrapRows) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(row.$1, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                          Text(row.$2, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AppColors.ink)),
                        ],
                      ),
                      if (row != wrapRows.last) const SizedBox(height: 11),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(t.homePlan, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              for (var i = 0; i < MockData.homePlan.length; i++) ...[
                ChecklistRow(
                  boxSize: 22,
                  title: arabic ? MockData.homePlan[i].titleAr : MockData.homePlan[i].titleEn,
                  meta: arabic ? MockData.homePlan[i].metaAr : MockData.homePlan[i].metaEn,
                  checked: appState.planSelected.contains(i),
                  onTap: () => appState.togglePlanItem(i),
                ),
                const SizedBox(height: 9),
              ],
              const SizedBox(height: 11),
              Text(t.collect, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(child: _CollectOption(
                    selected: appState.collectMethod == 'cash',
                    title: t.collectCash,
                    meta: t.collectCashMeta,
                    onTap: () => appState.setCollectMethod('cash'),
                  )),
                  const SizedBox(width: 9),
                  Expanded(child: _CollectOption(
                    selected: appState.collectMethod == 'app',
                    title: t.collectApp,
                    meta: t.collectAppMeta,
                    onTap: () => appState.setCollectMethod('app'),
                  )),
                ],
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: t.sendPlan,
                onPressed: () {
                  appState.resetSessionForNextVisit();
                  appState.showToast(t.tWrap);
                  context.go('/today');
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
          color: selected ? AppColors.tint : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppColors.teal : AppColors.cardBorder, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? AppColors.teal : AppColors.ink)),
            const SizedBox(height: 4),
            Text(meta, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: selected ? const Color(0xFF3D5B56) : AppColors.mutedLight)),
          ],
        ),
      ),
    );
  }
}
