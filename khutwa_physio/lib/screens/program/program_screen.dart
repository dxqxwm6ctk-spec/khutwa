import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 16 Home plan: who sent it and when, a 7-day adherence strip, the
/// exercises as checkboxes with their dose, and a sticky "Log today's
/// progress · N of M". 16b: the logged-today confirmation, the toast with
/// undo, and the "no plan yet" empty state. Ticks are saved as they happen;
/// logging marks the day done until local midnight.
class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  static const _dayLettersAr = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];
  static const _dayLettersEn = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      // The exercise endpoints are patient-authenticated; a guest has no
      // token, so skip the call and show the sign-in prompt instead.
      if (app.isLoggedIn) app.loadExerciseProgram();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final visit = app.homePlanVisit;
    final exercises = app.homePlanExercisesForPatient;
    final done = exercises.where((e) => app.exercisesDoneToday.contains(e.id)).length;
    final logged = app.loggedToday;
    final now = DateTime.now();
    final days = [for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    final week = [...app.weekLog.take(6), logged || app.exercisesDoneToday.isNotEmpty];
    final activeDays = week.where((d) => d).length;
    final therapist = visit?.providerName.pick(lang) ?? '';

    Widget body;
    if (!app.isLoggedIn) {
      body = KEmptyState(
        icon: TablerIcons.list_check,
        title: t.signInForPlan,
        body: t.noPlanBody,
        actionLabel: t.getStarted,
        onAction: () => context.go('/welcome'),
      );
    } else if (app.exercisesLoading && exercises.isEmpty) {
      body = const Column(
        children: [
          KSkeleton(height: 48),
          SizedBox(height: 16),
          KSkeleton(height: 72),
          SizedBox(height: 12),
          KSkeleton(height: 72),
        ],
      );
    } else if (exercises.isEmpty) {
      body = KEmptyState(icon: TablerIcons.list_check, title: t.noPlanTitle, body: t.noPlanBody);
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (visit?.scheduledAt != null)
            Text(t.fromTherapistSince(therapist, dayMonth(visit!.scheduledAt!, ar)), style: TextStyle(fontSize: 14, color: k.ink2)),
          if (logged) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: k.accentSoft, borderRadius: BorderRadius.circular(KRadius.md)),
              child: Row(
                children: [
                  Icon(TablerIcons.circle_check, size: 26, color: k.accentStrong),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.loggedTodayTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.accentStrong)),
                        Text(t.loggedTodayBody(activeDays), style: TextStyle(fontSize: 14, color: k.accentStrong)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(t.thisWeek, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: k.ink))),
              Text(t.daysOf7(activeDays), style: TextStyle(fontSize: 14, color: k.ink2)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < 7; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _DayCell(
                    letter: (ar ? _dayLettersAr : _dayLettersEn)[days[i].weekday - 1],
                    state: week[i] ? _Adherence.done : (i == 6 ? _Adherence.today : _Adherence.missed),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: k.line),
          for (final ex in exercises)
            _ExerciseRow(
              title: ex.title.pick(lang),
              dose: ex.meta.pick(lang),
              done: app.exercisesDoneToday.contains(ex.id),
              onTap: () => app.toggleExercise(ex.id),
            ),
        ],
      );
    }

    return Scaffold(
      appBar: KTopBar(title: t.homePlanTitle, onBack: () => context.canPop() ? context.pop() : context.go('/me')),
      body: RefreshIndicator(
        onRefresh: () async {
          if (app.isLoggedIn) await app.loadExerciseProgram();
        },
        child: ListView(padding: const EdgeInsets.fromLTRB(KSpace.screen, 4, KSpace.screen, 24), children: [body]),
      ),
      bottomNavigationBar: exercises.isEmpty || logged
          ? null
          : KStickyBar(
              action: FilledButton(
                onPressed: () async {
                  if (done == 0) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.tickAtLeastOne)));
                    return;
                  }
                  await app.setLoggedToday(true);
                  if (!context.mounted) return;
                  showKToast(context, t.loggedToast(firstNameOf(therapist)), onUndo: () => app.setLoggedToday(false));
                },
                child: Text(t.logTodayCount(done, exercises.length)),
              ),
            ),
    );
  }
}

enum _Adherence { done, today, missed }

/// Done = accent with a check; today = an `ink` outline; missed = sunken
/// with a dash.
class _DayCell extends StatelessWidget {
  const _DayCell({required this.letter, required this.state});

  final String letter;
  final _Adherence state;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final box = switch (state) {
      _Adherence.done => Container(
          height: 36,
          decoration: BoxDecoration(color: k.accent, borderRadius: BorderRadius.circular(8)),
          child: Icon(TablerIcons.check, size: 16, color: k.onAccent),
        ),
      _Adherence.today => Container(
          height: 36,
          decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: k.ink, width: 1.5)),
          child: Center(child: Container(width: 6, height: 6, decoration: BoxDecoration(color: k.ink, shape: BoxShape.circle))),
        ),
      _Adherence.missed => Container(
          height: 36,
          decoration: BoxDecoration(color: k.surfaceSunken, borderRadius: BorderRadius.circular(8)),
          child: Icon(TablerIcons.minus, size: 16, color: k.ink3),
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        box,
        const SizedBox(height: 4),
        Text(letter, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: state == _Adherence.today ? FontWeight.w600 : FontWeight.w400, color: k.ink2)),
      ],
    );
  }
}

/// A 28px checkbox (accent when checked), the exercise name, and its dose in
/// `accentStrong` 14/500.
class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.title, required this.dose, required this.done, required this.onTap});

  final String title;
  final String dose;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      checked: done,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: k.line))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: KMotion.state,
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: done ? k.accent : k.surface,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: done ? k.accent : k.lineStrong, width: 2),
                ),
                child: done ? Icon(TablerIcons.check, size: 18, color: k.onAccent) : null,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                    if (dose.isNotEmpty) Text(dose, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.accentStrong)),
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
