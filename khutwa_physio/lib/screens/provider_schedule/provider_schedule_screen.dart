import 'package:flutter/material.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "schedule" tab: a horizontal week strip and the
/// day's agenda (visits, open slots, blocked time). Ported from
/// khutwa_provider's screens/schedule_screen.dart.
class ProviderScheduleScreen extends StatelessWidget {
  const ProviderScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(t.providerSchedule, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => app.showToast(t.providerTBlock),
                    child: Text(t.providerBlockTime, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: KColors.teal)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 80,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                itemCount: MockData.providerWeekDays.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final d = MockData.providerWeekDays[i];
                  final selected = app.selectedDay == i;
                  return InkWell(
                    onTap: () => app.setDay(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 60,
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                        color: selected ? KColors.tealTint : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
                      ),
                      child: Column(
                        children: [
                          Text(arabic ? d.dowAr : d.dowEn,
                              style: TextStyle(fontSize: 11, color: selected ? const Color(0xFF3D5B56) : KColors.mutedFaint)),
                          const SizedBox(height: 5),
                          Text('${d.num}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: selected ? KColors.teal : KColors.ink)),
                          const SizedBox(height: 5),
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: selected ? KColors.teal : (d.hasVisit ? const Color(0xFFDDD4C6) : Colors.transparent),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                children: [
                  for (final a in MockData.providerAgenda)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 52,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 14),
                            child: Text(arabic ? a.timeAr : a.timeEn, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: KColors.mutedFaint)),
                          ),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              constraints: BoxConstraints(minHeight: a.isVisit ? 62 : 44),
                              padding: EdgeInsets.all(a.isVisit ? 13 : 12),
                              decoration: BoxDecoration(
                                color: a.isVisit ? Colors.white : (a.isBlocked ? const Color(0xFFF1EDE5) : Colors.transparent),
                                borderRadius: BorderRadius.circular(18),
                                border: a.isVisit
                                    ? Border.all(color: KColors.cardBorder)
                                    : (a.isBlocked
                                        ? Border.all(color: const Color(0xFFE5DDD0))
                                        : Border.all(color: KColors.trackOff, width: 1.5, style: BorderStyle.solid)),
                              ),
                              child: Row(
                                children: [
                                  if (a.isVisit) ...[
                                    Container(
                                      width: 36,
                                      height: 36,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                                      child: Text(arabic ? a.initialsAr : a.initialsEn,
                                          style: const TextStyle(color: KColors.teal, fontSize: 12, fontWeight: FontWeight.w600)),
                                    ),
                                    const SizedBox(width: 11),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          arabic ? a.titleAr : a.titleEn,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: a.isVisit ? FontWeight.w600 : FontWeight.w500,
                                            color: a.isVisit ? KColors.ink : (a.isBlocked ? KColors.mutedFaint : KColors.muted),
                                          ),
                                        ),
                                        if (a.isVisit) ...[
                                          const SizedBox(height: 3),
                                          Text(arabic ? a.metaAr : a.metaEn, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
