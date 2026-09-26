import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/checklist_row.dart';
import '../../widgets/primary_button.dart';

/// Provider (therapist) live-session screen: elapsed timer, protocol
/// checklist, pain score, and session notes. Ported from khutwa_provider's
/// screens/session_screen.dart, pushed at `/provider/session`.
class ProviderSessionScreen extends StatefulWidget {
  const ProviderSessionScreen({super.key});

  @override
  State<ProviderSessionScreen> createState() => _ProviderSessionScreenState();
}

class _ProviderSessionScreenState extends State<ProviderSessionScreen> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final app = pv.Provider.of<AppState>(context, listen: false);
    _noteController = TextEditingController(text: app.sessionNote);
    WidgetsBinding.instance.addPostFrameCallback((_) => app.loadTherapistExercises());
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final exercises = app.protocolExercises;

    final mm = app.secs ~/ 60;
    final ss = app.secs % 60;
    final elapsed = '$mm:${ss.toString().padLeft(2, '0')}';
    final scheduledMinutes = app.currentVisit.durationMinutes;
    final pct = (app.secs / (scheduledMinutes * 60) * 100).clamp(0, 100).round();

    final painLabels = [t.providerPainNone, t.providerPainMild, t.providerPainMild, t.providerPainMod, t.providerPainMod, t.providerPainHigh];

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
                      app.stopSessionTimer();
                      context.pop();
                    },
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: KColors.cardBorder)),
                      child: const Icon(Icons.arrow_back, size: 19),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(t.providerSessionInProgress, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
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
                      decoration: BoxDecoration(color: KColors.ink, borderRadius: BorderRadius.circular(26)),
                      child: Column(
                        children: [
                          Text(t.providerElapsed, style: TextStyle(fontSize: 12.5, letterSpacing: 1.4, color: Colors.white.withValues(alpha: 0.6))),
                          const SizedBox(height: 14),
                          Text(elapsed, style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w600, color: KColors.bg, height: 1)),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.16),
                              valueColor: const AlwaysStoppedAnimation(KColors.orange),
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
                        Text(t.providerProtocol, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(
                          arabic
                              ? '${app.doneExerciseIdx.length} من ${exercises.length}'
                              : '${app.doneExerciseIdx.length} of ${exercises.length}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (exercises.isEmpty) ...[
                      Text(t.providerNoExercises, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                      const SizedBox(height: 10),
                    ],
                    for (var i = 0; i < exercises.length; i++) ...[
                      ChecklistRow(
                        title: exercises[i].title.pick(app.lang),
                        meta: exercises[i].meta.pick(app.lang),
                        checked: app.doneExerciseIdx.contains(i),
                        onTap: () => app.toggleExerciseDone(i),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 12),
                    Text(t.providerPainScore, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Row(
                      children: [
                        for (var i = 0; i < 6; i++) ...[
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: i < 5 ? 6 : 0),
                              child: InkWell(
                                onTap: () => app.setPain(i),
                                borderRadius: BorderRadius.circular(13),
                                child: Container(
                                  height: 46,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: app.pain == i ? KColors.teal : Colors.white,
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(color: app.pain == i ? KColors.teal : KColors.cardBorder, width: 1.5),
                                  ),
                                  child: Text(
                                    '${i * 2}',
                                    style: TextStyle(
                                      color: app.pain == i ? KColors.bg : const Color(0xFF4F6663),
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
                    Text(painLabels[app.pain], style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: KColors.muted)),
                    const SizedBox(height: 20),
                    Text(t.providerSessionNotes, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 11),
                    Container(
                      constraints: const BoxConstraints(minHeight: 96),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: KColors.cardBorder)),
                      padding: const EdgeInsets.all(14),
                      child: TextField(
                        controller: _noteController,
                        onChanged: app.setSessionNote,
                        maxLines: null,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300, color: KColors.ink, height: 1.7),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: t.providerNotesPh,
                          hintStyle: const TextStyle(color: KColors.mutedFaint, fontSize: 14),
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
                    label: t.providerEndSession,
                    onPressed: () {
                      app.stopSessionTimer();
                      context.push('/provider/wrap');
                    },
                  ),
                  const SizedBox(height: 10),
                  Text(t.providerEndHint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: KColors.mutedFaint, height: 1.6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
