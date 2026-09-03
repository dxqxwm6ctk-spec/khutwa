import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/sticky_bottom_bar.dart';

class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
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
    final lang = app.lang;
    final ar = lang == 'ar';
    final exercises = app.exercisesCatalog;
    final total = exercises.length;
    final done = app.exercisesDoneToday.length;
    final pct = total == 0 ? 0.0 : done / total;
    // The programme is attributed to whichever therapist the patient last
    // opened; null until one is loaded, in which case the byline is hidden.
    final therapist = app.selectedProviderDetail;
    final therapistName = therapist?.name.pick(lang);
    // Real next appointment, if the patient has one; the banner is hidden
    // rather than showing an invented date.
    final nextVisitLabel = app.upcomingBookings.isNotEmpty
        ? app.upcomingBookings.first.detail.pick(lang)
        : null;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [KColors.orange, Color(0xFFA94F22)]),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Material(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(13),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(13),
                                onTap: () => context.pop(),
                                child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_rounded, color: KColors.orangeTint)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(t.exerciseProgram, style: const TextStyle(color: KColors.orangeTint, fontWeight: FontWeight.w700, fontSize: 18)),
                                  if (therapistName != null)
                                    Text(
                                      ar ? 'من $therapistName' : 'from $therapistName',
                                      style: TextStyle(color: KColors.orangeTint.withValues(alpha: 0.76), fontSize: 12),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Only today's completion is tracked server-side;
                        // session-count and streak have no backing data yet,
                        // so they are not shown rather than invented.
                        Row(
                          children: [
                            _statTile(
                              '${localizeNumber(done, lang)} / ${localizeNumber(total, lang)}',
                              t.todaysExercises,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(t.todaysExercises, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                          Text('${localizeNumber(done, lang)} / ${localizeNumber(total, lang)}',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: KColors.orange)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(value: pct, minHeight: 8, backgroundColor: KColors.hoverBg, color: KColors.orange),
                      ),
                      const SizedBox(height: 12),
                      if (!app.isLoggedIn)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  ar
                                      ? 'سجّل الدخول لعرض برنامجك'
                                      : 'Sign in to see your programme',
                                  style: const TextStyle(color: KColors.muted),
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => context.go('/welcome'),
                                  child: Text(t.getStarted),
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (app.exercisesLoading && exercises.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (exercises.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              ar ? 'لا توجد تمارين بعد' : 'No exercises yet',
                              style: const TextStyle(color: KColors.muted),
                            ),
                          ),
                        )
                      else
                        for (final ex in exercises) ...[
                          _ExerciseTile(
                            title: ex.title.pick(lang),
                            meta: ex.meta.pick(lang),
                            done: app.exercisesDoneToday.contains(ex.id),
                            onTap: () => app.toggleExercise(ex.id),
                          ),
                          const SizedBox(height: 10),
                        ],
                      if (nextVisitLabel != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(18)),
                          child: Text(
                            ar ? 'الجلسة المنزلية القادمة: $nextVisitLabel' : 'Next home visit: $nextVisitLabel',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF3D5B56)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Each tick is saved to the server as it happens, so this is a
          // status line rather than a submit button.
          StickyBottomBar(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: app.dayLogged ? KColors.disabled : KColors.teal,
              ),
              onPressed: null,
              child: Text(app.dayLogged ? t.loggedToday : t.logDay),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile(String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 9),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: KColors.orangeTint.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(17)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: KColors.orangeTint)),
            Text(label, style: TextStyle(fontSize: 11, color: KColors.orangeTint.withValues(alpha: 0.7))),
          ],
        ),
      ),
    );
  }
}

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.title, required this.meta, required this.done, required this.onTap});

  final String title;
  final String meta;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: done ? KColors.tealTint : Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: done ? const Color(0xFFCFE1DB) : KColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: done ? KColors.teal : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: done ? KColors.teal : KColors.dashedBorder, width: 2),
              ),
              child: done ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: done ? const Color(0xFF3D5B56) : KColors.ink,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(meta, style: const TextStyle(fontSize: 12, color: KColors.mutedFaint)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
