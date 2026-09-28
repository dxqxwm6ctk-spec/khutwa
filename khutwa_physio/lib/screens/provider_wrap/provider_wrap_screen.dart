import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/exercise.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/no_visit_open.dart';
import '../provider_session/provider_session_screen.dart' show painBand;

/// 23 Close the visit: summary figures, the home-plan picker (search the
/// library, tick exercises; at least one when the admin requires it), the
/// fee breakdown and a "received in cash" confirmation with the commission
/// note, then "Send the plan and close the visit" back to Today. Pushed at
/// `/provider/wrap`.
class ProviderWrapScreen extends StatefulWidget {
  const ProviderWrapScreen({super.key});

  @override
  State<ProviderWrapScreen> createState() => _ProviderWrapScreenState();
}

class _ProviderWrapScreenState extends State<ProviderWrapScreen> {
  final _search = TextEditingController();

  /// The body-area chip in the plan picker; null shows every exercise.
  String? _category;
  bool _cashReceived = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _close(AppState app, AppLocalizations t) async {
    if (app.requireHomePlan && app.planSelected.isEmpty && app.homePlanExercises.isNotEmpty) {
      app.showToast(t.pickOneExercise);
      return;
    }
    if (!_cashReceived) {
      app.showToast(t.confirmCashFirst);
      return;
    }
    if (await app.submitWrapUp()) {
      app.showToast(t.providerTWrap);
      if (mounted) context.go('/provider/today');
    }
  }

  /// The dose editor: sets, reps or a hold in seconds, and times a day.
  Future<void> _editDose(AppState app, int i) async {
    final t = AppLocalizations.of(context)!;
    final e = app.planExercise(i);
    var d = e.dose;
    // Exercises with no structured default start from a common dose.
    d = Dose(
      sets: d.sets ?? 3,
      reps: d.holdSeconds == null ? (d.reps ?? 10) : null,
      holdSeconds: d.holdSeconds,
      timesPerDay: d.timesPerDay ?? 1,
    );
    final saved = await showKSheet<Dose>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final hold = d.holdSeconds != null;
          return KSheet(
            title: '${t.doseEditorTitle} · ${e.title.pick(app.lang)}',
            primary: KPrimaryButton(label: t.doseSave, onPressed: () => Navigator.of(ctx).pop(d)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Stepper(label: t.doseSets, value: d.sets!, min: 1, max: 10, onChanged: (v) => setSheet(() => d = d.copyWith(sets: v))),
                const SizedBox(height: 16),
                KSegmented<bool>(
                  segments: [(false, t.doseReps), (true, t.doseHold)],
                  selected: hold,
                  onChanged: (h) => setSheet(() => d = h ? d.copyWith(holdSeconds: 30, clearReps: true) : d.copyWith(reps: 10, clearHold: true)),
                ),
                const SizedBox(height: 8),
                hold
                    ? _Stepper(label: t.doseHold, value: d.holdSeconds!, min: 5, max: 300, step: 5, onChanged: (v) => setSheet(() => d = d.copyWith(holdSeconds: v)))
                    : _Stepper(label: t.doseReps, value: d.reps!, min: 1, max: 50, onChanged: (v) => setSheet(() => d = d.copyWith(reps: v))),
                const SizedBox(height: 8),
                _Stepper(label: t.doseTimesPerDay, value: d.timesPerDay!, min: 1, max: 5, onChanged: (v) => setSheet(() => d = d.copyWith(timesPerDay: v))),
                const SizedBox(height: 12),
                Text(d.label.pick(app.lang), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: ctx.k.accentStrong)),
              ],
            ),
          );
        },
      ),
    );
    if (saved != null) app.setPlanDose(i, saved);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    if (app.currentVisit.appointmentId.isEmpty) return const NoVisitOpen();
    final k = context.k;
    final ar = app.isArabic;
    final v = app.currentVisit;
    final plan = app.homePlanExercises;
    final q = _search.text.trim().toLowerCase();
    final shown = [
      for (var i = 0; i < plan.length; i++)
        if ((q.isEmpty || '${plan[i].title.ar} ${plan[i].title.en}'.toLowerCase().contains(q)) &&
            (_category == null || plan[i].category == _category))
          i,
    ];
    final categoryLabels = {
      'KNEE': t.catKnee,
      'BACK': t.catBack,
      'SHOULDER': t.catShoulder,
      'NECK': t.catNeck,
      'BALANCE': t.catBalance,
      'GENERAL': t.catGeneral,
    };
    final categories = [for (final c in categoryLabels.keys) if (plan.any((e) => e.category == c)) c];
    final total = v.amountToCollect;
    final commission = v.commissionPct == null ? null : total * v.commissionPct! / 100;

    Widget figure(String value, String label) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: k.ink)),
                Text(label, style: TextStyle(fontSize: 13, color: k.ink2)),
              ],
            ),
          ),
        );

    Widget line(String label, int amount, {String? caption}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: label, style: TextStyle(fontSize: 15, color: k.ink)),
                      if (caption != null) TextSpan(text: ' · $caption', style: TextStyle(fontSize: 13, color: k.ink2)),
                    ],
                  ),
                ),
              ),
              Text(money(amount), style: TextStyle(fontSize: 15, color: k.ink)),
            ],
          ),
        );

    return Scaffold(
      appBar: KTopBar(title: t.closeVisitTitle, onBack: () => context.pop()),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(KSpace.screen, 0, KSpace.screen, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: k.line))),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  figure(t.minutesAbbr((app.secs / 60).round()), t.figDuration),
                  VerticalDivider(color: k.line, width: 1),
                  figure('${app.doneExerciseIdx.length}/${app.protocolExercises.length}', t.figExercises),
                  VerticalDivider(color: k.line, width: 1),
                  figure('${app.pain}', t.figPain(painBand(t, app.pain))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(t.homePlanTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink))),
              if (app.requireHomePlan) Text(t.atLeastOneRequired, style: TextStyle(fontSize: 13, color: k.ink2)),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _search,
            decoration: InputDecoration(
              hintText: t.searchLibrary,
              prefixIcon: Icon(TablerIcons.search, size: 20, color: k.ink2),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
          if (categories.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                KChoiceChip(label: t.catAll, selected: _category == null, onTap: () => setState(() => _category = null)),
                for (final c in categories)
                  KChoiceChip(label: categoryLabels[c]!, selected: _category == c, onTap: () => setState(() => _category = _category == c ? null : c)),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
            clipBehavior: Clip.antiAlias,
            child: Material(
              color: Colors.transparent,
              child: Column(
                children: [
                  if (plan.isEmpty || shown.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(plan.isEmpty ? t.providerNoExercises : t.noExercisesFound, style: TextStyle(fontSize: 14, color: k.ink3)),
                    ),
                  for (var j = 0; j < shown.length; j++)
                    KCheckRow(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      divider: j < shown.length - 1,
                      title: plan[shown[j]].title.pick(app.lang),
                      subtitle: app.planExercise(shown[j]).meta.pick(app.lang),
                      checked: app.planSelected.contains(shown[j]),
                      onTap: () => app.togglePlanItem(shown[j]),
                      trailingWidget: IconButton(
                        tooltip: t.doseEdit,
                        onPressed: () => _editDose(app, shown[j]),
                        icon: Icon(TablerIcons.adjustments, size: 20, color: app.planDoses.containsKey(plan[shown[j]].id) ? k.accentStrong : k.ink3),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(t.feeCollection, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
          const SizedBox(height: 10),
          KCard(
            child: Column(
              children: [
                line(t.sessionFee, v.fee),
                if (v.transportFee > 0) line(t.transportFee, v.transportFee),
                if (v.carriedLateFees > 0) line(t.lateFeeLine, v.carriedLateFees),
                Divider(color: k.lineStrong, height: 20),
                Row(
                  children: [
                    Expanded(child: Text(t.totalDue, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink))),
                    Text('${money(total)} ${currency(ar)}', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: k.ink)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          KCard(
            selected: _cashReceived,
            onTap: () => setState(() => _cashReceived = !_cashReceived),
            child: KCheckRow(
              padding: EdgeInsets.zero,
              divider: false,
              title: t.receivedCash(money(total)),
              subtitle: commission == null ? null : t.commissionNote('${v.commissionPct}', money(commission)),
              checked: _cashReceived,
              onTap: () => setState(() => _cashReceived = !_cashReceived),
            ),
          ),
        ],
      ),
      bottomNavigationBar: KStickyBar(
        action: KPrimaryButton(
          label: t.sendAndClose,
          loading: app.wrapUpSubmitting,
          onPressed: () => _close(app, t),
        ),
      ),
    );
  }
}

/// A label with − / + buttons around a number.
class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.min, required this.max, required this.onChanged, this.step = 1});

  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    Widget button(IconData icon, int? next) => IconButton.outlined(
          onPressed: next == null ? null : () => onChanged(next),
          icon: Icon(icon, size: 20),
          style: IconButton.styleFrom(side: BorderSide(color: k.lineStrong), fixedSize: const Size(44, 44)),
        );
    return Row(
      children: [
        Expanded(child: Text(label, style: TextStyle(fontSize: 16, color: k.ink))),
        button(TablerIcons.minus, value - step >= min ? value - step : null),
        SizedBox(width: 56, child: Text('$value', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink))),
        button(TablerIcons.plus, value + step <= max ? value + step : null),
      ],
    );
  }
}
