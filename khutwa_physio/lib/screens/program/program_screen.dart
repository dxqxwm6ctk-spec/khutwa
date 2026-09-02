import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/sticky_bottom_bar.dart';

class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';
    final p = MockData.providerById(0);
    final total = MockData.exercises.length;
    final done = app.exercisesDoneToday.length;
    final pct = total == 0 ? 0.0 : done / total;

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
                                  Text(
                                    ar ? 'برنامج الرُكبة — ${p.name.pick(lang)}' : 'Knee programme — ${p.name.pick(lang)}',
                                    style: TextStyle(color: KColors.orangeTint.withValues(alpha: 0.76), fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            _statTile(ar ? '٣ / ٨' : '3 / 8', t.sessionsProgress),
                            _statTile(localizeNumber(6, lang), t.streakDays),
                            _statTile(localizeNumber(done * 4, lang), t.minutes),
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
                      for (final ex in MockData.exercises) ...[
                        _ExerciseTile(
                          title: ex.title.pick(lang),
                          meta: ex.meta.pick(lang),
                          done: app.exercisesDoneToday.contains(ex.id),
                          onTap: () => app.toggleExercise(ex.id),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 12),
                      Text(t.therapistNote, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: KColors.cardBorder)),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: KColors.tealTint,
                              child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 12)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                ar
                                    ? 'إذا حسّيت شد بالعضلة الخلفية، خفّف التكرارات للنصف ولا توقف البرنامج.'
                                    : 'If your hamstring tightens, cut the reps in half rather than stopping.',
                                style: const TextStyle(fontSize: 13.5, color: KColors.bodyText, height: 1.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(18)),
                        child: Text(
                          ar ? 'الجلسة المنزلية القادمة: الأحد ٥:٣٠م' : 'Next home visit: Sunday 5:30 PM',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF3D5B56)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StickyBottomBar(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: app.dayLogged ? KColors.disabled : KColors.teal),
              onPressed: app.dayLogged
                  ? null
                  : () {
                      app.logDay();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.loggedToday)));
                    },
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
