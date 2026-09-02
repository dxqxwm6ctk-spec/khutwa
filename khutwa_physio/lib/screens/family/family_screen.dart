import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(t.family)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            ar ? 'احجز لأي فرد من نفس الحساب — كل واحد بملف وخطة مستقلة.' : 'Book for anyone from the same account — each keeps their own file and plan.',
            style: const TextStyle(fontSize: 13.5, color: KColors.muted, height: 1.7),
          ),
          const SizedBox(height: 18),
          for (final f in MockData.familyMembers) ...[
            GestureDetector(
              onTap: () => app.selectFamilyMember(f.id),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: app.selectedFamilyMemberId == f.id ? KColors.teal : KColors.cardBorder,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: f.id == 'self' ? KColors.orangeTint : KColors.tealTint,
                          child: Text(f.initials, style: TextStyle(color: f.id == 'self' ? KColors.orange : KColors.teal, fontWeight: FontWeight.w700, fontSize: 14)),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(f.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                    decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(99)),
                                    child: Text(f.relation.pick(lang), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: KColors.muted)),
                                  ),
                                ],
                              ),
                              Text(
                                '${ar ? "العمر" : "Age"} ${localizeNumber(f.age, lang)} ${ar ? "سنة" : "yrs"}',
                                style: const TextStyle(fontSize: 12, color: KColors.mutedFaint),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: f.hasActivePlan ? KColors.tealTint : KColors.hoverBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              f.hasActivePlan ? t.activePlan : t.noActivePlan,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: f.hasActivePlan ? KColors.teal : KColors.mutedFaint),
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 15)),
                          onPressed: () {
                            app.selectFamilyMember(f.id);
                            context.go('/search');
                          },
                          child: Text(t.bookForThem, style: const TextStyle(fontSize: 13.5)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(17),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(t.addFamilyMember)),
              ),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: KColors.dashedBorder, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_rounded, size: 18, color: KColors.teal),
                    const SizedBox(width: 8),
                    Text(t.addFamilyMember, style: const TextStyle(fontWeight: FontWeight.w700, color: KColors.teal, fontSize: 14.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(18)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded, size: 17, color: KColors.teal),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ar ? 'حجزك لفرد عائلة يشاركه التقارير والخطة معك.' : 'Booking for a family member shares their reports and plan with you.',
                    style: const TextStyle(fontSize: 12.5, color: Color(0xFF3D5B56), height: 1.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
