import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../models/visit.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/primary_button.dart';

class VisitDetailScreen extends StatelessWidget {
  final AppState appState;
  final Strings t;
  const VisitDetailScreen({super.key, required this.appState, required this.t});

  @override
  Widget build(BuildContext context) {
    final visit = appState.currentVisit;
    final arabic = appState.arabic;
    final tagBg = visit.status == VisitStatus.enRoute
        ? AppColors.orangeTint
        : visit.status == VisitStatus.done
            ? const Color(0xFFEDF3EF)
            : AppColors.tint;
    final tagFg = visit.status == VisitStatus.enRoute
        ? AppColors.orange
        : visit.status == VisitStatus.done
            ? AppColors.success
            : AppColors.teal;
    final statusLabel = visit.status == VisitStatus.enRoute
        ? t.stEnRoute
        : visit.status == VisitStatus.done
            ? t.stDone
            : t.stNext;

    final rows = [
      (t.rowPatient, arabic ? visit.nameAr : visit.nameEn, FontWeight.w600, AppColors.ink),
      (t.rowCondition, arabic ? visit.conditionAr : visit.conditionEn, FontWeight.w400, const Color(0xFF4F6663)),
      (t.rowSession, '${arabic ? "اليوم" : "Today"} ${arabic ? visit.timeAr : visit.timeEn}', FontWeight.w400, const Color(0xFF4F6663)),
      (t.rowAddress, arabic ? visit.addressAr : visit.addressEn, FontWeight.w400, const Color(0xFF4F6663)),
      (t.rowFee, t.money(visit.fee), FontWeight.w600, AppColors.teal),
      (t.rowPay, visit.paidCash ? t.paidCash : t.paidCard, FontWeight.w400, const Color(0xFF4F6663)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.cardBorder))),
              child: Row(
                children: [
                  _BackButton(onTap: () => context.pop()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.visitDetails, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('${arabic ? "اليوم" : "Today"} ${arabic ? visit.timeAr : visit.timeEn} — ${arabic ? visit.durAr : visit.durEn}',
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(99)),
                    child: Text(statusLabel, style: TextStyle(color: tagFg, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(17),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.cardBorder)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(17)),
                                child: Text(arabic ? visit.initialsAr : visit.initialsEn,
                                    style: const TextStyle(color: AppColors.teal, fontSize: 15, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(arabic ? visit.nameAr : visit.nameEn, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 4),
                                    Text(arabic ? visit.areaAr : visit.areaEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.muted)),
                                  ],
                                ),
                              ),
                              InkWell(
                                onTap: () => appState.showToast(t.tCall),
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: AppColors.tint, borderRadius: BorderRadius.circular(14)),
                                  child: const Icon(Icons.call_outlined, color: AppColors.teal, size: 17),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Container(
                              padding: const EdgeInsets.only(top: 14),
                              decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider))),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final row in rows) ...[
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(width: 96, child: Text(row.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight))),
                                        Expanded(child: Text(row.$2, style: TextStyle(fontSize: 13.5, fontWeight: row.$3, color: row.$4, height: 1.6))),
                                      ],
                                    ),
                                    const SizedBox(height: 11),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(t.patientNote, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(color: AppColors.orangeTint, borderRadius: BorderRadius.circular(19), border: Border.all(color: AppColors.orangeTintBorder)),
                      child: Text(arabic ? visit.noteAr : visit.noteEn,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w300, color: Color(0xFF7A3A17), height: 1.8)),
                    ),
                    const SizedBox(height: 22),
                    Text(t.attachments, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    for (final f in MockData.visitFiles) ...[
                      InkWell(
                        onTap: () => appState.showToast(t.tFile),
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.cardBorder)),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: f.isImage ? AppColors.orangeTint : AppColors.tint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(arabic ? f.kindAr : f.kindEn,
                                    style: TextStyle(color: f.isImage ? AppColors.orange : AppColors.teal, fontSize: 11.5, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(arabic ? f.titleAr : f.titleEn, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                                    const SizedBox(height: 3),
                                    Text(arabic ? f.metaAr : f.metaEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              child: Column(
                children: [
                  PrimaryButton(
                    label: appState.visitStarted ? t.startSession : t.arrived,
                    background: appState.visitStarted ? AppColors.teal : AppColors.orange,
                    onPressed: () {
                      if (appState.visitStarted) {
                        appState.startSessionTimer();
                        context.push('/session');
                      } else {
                        appState.markArrived();
                        appState.showToast(t.tArrived);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: OutlinedButton(
                        onPressed: () => appState.showToast(t.tNav),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: AppColors.cardBorder),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(t.navigate, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      )),
                      const SizedBox(width: 10),
                      Expanded(child: OutlinedButton(
                        onPressed: () => appState.showToast(t.tResched),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF4F6663),
                          side: const BorderSide(color: AppColors.cardBorder),
                          minimumSize: const Size.fromHeight(48),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(t.reschedule, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      )),
                    ],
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

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.cardBorder)),
        child: const Icon(Icons.arrow_back, size: 19),
      ),
    );
  }
}
