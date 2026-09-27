import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/no_visit_open.dart';

/// The label for a pain score (0–10) in the four bands of the design.
String painBand(AppLocalizations t, int score, {bool reassess = false}) => switch (score) {
      0 => t.painNone,
      <= 3 => t.painMild,
      <= 6 => t.painModerate,
      _ => reassess ? t.painSevereReassess : t.painSevere,
    };

/// 22 Session in progress: the "in session" chip, a large elapsed timer,
/// the protocol checklist, a 0–10 pain row with its bands, notes, and "End
/// session" (ink fill). Pushed at `/provider/session`.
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
    if (app.currentVisit.appointmentId.isEmpty) return const NoVisitOpen();
    final k = context.k;
    final ar = app.isArabic;
    final v = app.currentVisit;
    final exercises = app.protocolExercises;
    final h = app.secs ~/ 3600, m = (app.secs % 3600) ~/ 60, s = app.secs % 60;
    final elapsed = h > 0
        ? '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
        : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    final started = v.startedAt ?? DateTime.now().subtract(Duration(seconds: app.secs));

    return Scaffold(
      appBar: KTopBar(
        title: [ar ? v.nameAr : v.nameEn, ar ? v.conditionAr : v.conditionEn].where((x) => x.isNotEmpty).join(' · '),
        onBack: () {
          app.stopSessionTimer();
          context.pop();
        },
        actions: const [Padding(padding: EdgeInsetsDirectional.only(end: 12), child: KStatusChip(stage: VisitStage.inSession))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 24),
        children: [
          Center(
            child: Text(
              elapsed,
              style: TextStyle(fontSize: 64, fontWeight: FontWeight.w300, color: k.ink, height: 1.2, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
          Center(
            child: Text(t.startedPlanned(clockTime(started, ar), v.durationMinutes), style: TextStyle(fontSize: 14, color: k.ink2)),
          ),
          const SizedBox(height: 16),
          Divider(color: k.line),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text(t.protocolTitle, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink))),
              Text(t.nOfM(app.doneExerciseIdx.length, exercises.length), style: TextStyle(fontSize: 14, color: k.ink2)),
            ],
          ),
          const SizedBox(height: 4),
          if (exercises.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(t.providerNoExercises, style: TextStyle(fontSize: 14, color: k.ink3)),
            ),
          for (var i = 0; i < exercises.length; i++)
            KCheckRow(
              title: exercises[i].title.pick(app.lang),
              trailing: exercises[i].meta.pick(app.lang),
              checked: app.doneExerciseIdx.contains(i),
              onTap: () => app.toggleExerciseDone(i),
            ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(t.painAfter, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink))),
              Text('${app.pain} · ${painBand(t, app.pain)}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.accentStrong)),
            ],
          ),
          const SizedBox(height: 10),
          _PainRow(value: app.pain, onChanged: app.setPain),
          const SizedBox(height: 20),
          TextField(
            controller: _noteController,
            onChanged: app.setSessionNote,
            minLines: 3,
            maxLines: 6,
            style: TextStyle(fontSize: 16, color: k.ink, height: 1.6),
            decoration: InputDecoration(hintText: t.providerNotesPh, hintMaxLines: 3),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: k.surface, border: Border(top: BorderSide(color: k.line))),
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(KSpace.screen, 12, KSpace.screen, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: k.ink, foregroundColor: k.bg),
                  onPressed: () {
                    app.stopSessionTimer();
                    context.push('/provider/wrap');
                  },
                  icon: const Icon(TablerIcons.player_stop, size: 20),
                  label: Text(t.endSession),
                ),
                const SizedBox(height: 6),
                Text(t.endHint, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: k.ink2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Eleven cells 0–10 with the selected one `accent`, and the four bands
/// underneath (0 none, 1–3 mild, 4–6 moderate, 7–10 severe).
class _PainRow extends StatelessWidget {
  const _PainRow({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final k = context.k;
    // The band each score belongs to, and the band's cell span.
    const bands = [(0, 0), (1, 3), (4, 6), (7, 10)];
    final bandLabels = [t.painNone, t.painMild, t.painModerate, t.painSevereReassess];
    final activeBand = bands.indexWhere((b) => value >= b.$1 && value <= b.$2);
    // The scale reads 0 → 10 in the reading direction.
    return Column(
        children: [
          Row(
            children: [
              for (var i = 0; i <= 10; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: value == i,
                    label: '$i',
                    child: Material(
                      color: value == i ? k.accent : k.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                        side: BorderSide(color: value == i ? k.accent : k.lineStrong),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(6),
                        onTap: () => onChanged(i),
                        child: SizedBox(
                          height: 44,
                          child: Center(
                            child: Text(
                              '$i',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: value == i ? k.onAccent : k.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var b = 0; b < bands.length; b++) ...[
                if (b > 0) const SizedBox(width: 4),
                Expanded(
                  flex: bands[b].$2 - bands[b].$1 + 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(height: 2, color: b == activeBand ? k.accent : k.line),
                      const SizedBox(height: 4),
                      Text(
                        bandLabels[b],
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: b == activeBand ? FontWeight.w600 : FontWeight.w400,
                          color: b == activeBand ? k.accentStrong : k.ink2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
    );
  }
}
