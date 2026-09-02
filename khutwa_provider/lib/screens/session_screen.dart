import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../data/mock_data.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/checklist_row.dart';
import '../widgets/primary_button.dart';

class SessionScreen extends StatefulWidget {
  final AppState appState;
  final Strings t;
  const SessionScreen({super.key, required this.appState, required this.t});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.appState.sessionNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final t = widget.t;
    final arabic = appState.arabic;
    final exercises = MockData.exercises;

    final mm = appState.secs ~/ 60;
    final ss = appState.secs % 60;
    final elapsed = '$mm:${ss.toString().padLeft(2, '0')}';
    final scheduledMinutes = appState.currentVisit.durationMinutes;
    final pct = (appState.secs / (scheduledMinutes * 60) * 100).clamp(0, 100).round();

    final painLabels = [t.painNone, t.painMild, t.painMild, t.painMod, t.painMod, t.painHigh];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      appState.stopSessionTimer();
                      context.pop();
                    },
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: AppColors.cardBorder)),
                      child: const Icon(Icons.arrow_back, size: 19),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(t.sessionInProgress, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(26)),
                      child: Column(
                        children: [
                          Text(t.elapsed, style: TextStyle(fontSize: 12.5, letterSpacing: 1.4, color: Colors.white.withValues(alpha: 0.6))),
                          const SizedBox(height: 14),
                          Text(elapsed, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w600, color: AppColors.bgCream, height: 1)),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.16),
                              valueColor: const AlwaysStoppedAnimation(AppColors.orange),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(arabic ? 'من $scheduledMinutes دقيقة مجدولة' : 'of $scheduledMinutes scheduled minutes',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.62))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(t.protocol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(
                          arabic
                              ? '${appState.doneExerciseIdx.length} من ${exercises.length}'
                              : '${appState.doneExerciseIdx.length} of ${exercises.length}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.mutedLight),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (var i = 0; i < exercises.length; i++) ...[
                      ChecklistRow(
                        title: arabic ? exercises[i].titleAr : exercises[i].titleEn,
                        meta: arabic ? exercises[i].metaAr : exercises[i].metaEn,
                        checked: appState.doneExerciseIdx.contains(i),
                        onTap: () => appState.toggleExerciseDone(i),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 12),
                    Text(t.painScore, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        for (var i = 0; i < 6; i++) ...[
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i < 5 ? 6 : 0),
                              child: InkWell(
                                onTap: () => appState.setPain(i),
                                borderRadius: BorderRadius.circular(13),
                                child: Container(
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: appState.pain == i ? AppColors.teal : Colors.white,
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(color: appState.pain == i ? AppColors.teal : AppColors.cardBorder, width: 1.5),
                                  ),
                                  child: Text(
                                    '${i * 2}',
                                    style: TextStyle(
                                      color: appState.pain == i ? AppColors.bgCream : const Color(0xFF4F6663),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(painLabels[appState.pain], style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: AppColors.muted)),
                    const SizedBox(height: 20),
                    Text(t.sessionNotes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Container(
                      constraints: const BoxConstraints(minHeight: 96),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.cardBorder)),
                      padding: const EdgeInsets.all(14),
                      child: TextField(
                        controller: _noteController,
                        onChanged: appState.setSessionNote,
                        maxLines: null,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300, color: AppColors.ink, height: 1.7),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: t.notesPh,
                          hintStyle: const TextStyle(color: AppColors.mutedLight, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                children: [
                  PrimaryButton(
                    label: t.endSession,
                    onPressed: () {
                      appState.stopSessionTimer();
                      context.push('/wrap');
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(t.endHint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.mutedLight, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
