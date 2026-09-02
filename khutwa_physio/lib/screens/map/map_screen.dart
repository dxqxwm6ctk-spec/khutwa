import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/fake_map.dart';
import '../../widgets/star_rating.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int selected = 0;

  static const _positions = [
    (0.24, 0.30),
    (0.58, 0.20),
    (0.40, 0.56),
    (0.16, 0.66),
    (0.70, 0.62),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final sel = MockData.providers[selected];

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                const FakeMapBackground(),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          for (var i = 0; i < MockData.providers.length; i++)
                            Positioned(
                              left: constraints.maxWidth * _positions[i].$1,
                              top: constraints.maxHeight * _positions[i].$2,
                              child: MapPin(
                                priceLabel: localizeNumber(MockData.providers[i].price, lang),
                                selected: selected == i,
                                onTap: () => setState(() => selected = i),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        Material(
                          color: KColors.bg,
                          borderRadius: BorderRadius.circular(13),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(13),
                            onTap: () => context.pop(),
                            child: const SizedBox(width: 40, height: 40, child: Icon(Icons.arrow_back_rounded)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(14), border: Border.all(color: KColors.cardBorder)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(t.nearbyTherapists, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
                                Text(
                                  lang == 'ar' ? '٥ أخصائيين خلال ٨ كم' : '5 therapists within 8 km',
                                  style: const TextStyle(fontSize: 11, color: KColors.muted),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
                          onPressed: () => context.go('/search'),
                          child: Text(lang == 'ar' ? 'قائمة' : 'List', style: const TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 18 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: KColors.bg, border: Border(top: BorderSide(color: KColors.cardBorder))),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: KColors.tealTint,
                      child: Text(sel.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sel.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
                          Text(sel.spec.pick(lang), style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
                          Row(children: [StarRating(rating: sel.rating), const SizedBox(width: 5), Text(sel.area.pick(lang), style: const TextStyle(fontSize: 12, color: KColors.mutedFaint))]),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${localizeNumber(sel.price, lang)} ${lang == "ar" ? "د.أ" : "JOD"}',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: KColors.teal, fontSize: 16)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 12),
                        decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                        child: Text(sel.next.pick(lang), style: const TextStyle(color: KColors.teal, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 9),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46), padding: const EdgeInsets.symmetric(horizontal: 18)),
                      onPressed: () {
                        app.selectProvider(sel.id);
                        context.push('/physio/${sel.id}');
                      },
                      child: Text(t.viewProfile, style: const TextStyle(fontSize: 14.5)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
