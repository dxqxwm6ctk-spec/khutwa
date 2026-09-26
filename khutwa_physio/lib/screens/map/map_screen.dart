import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/location.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/fake_map.dart' show MapPin;
import '../../widgets/khutwa_map.dart';
import '../../widgets/star_rating.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int selected = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.providers.isEmpty) app.loadProviders();
    });
  }

  final _map = MapController();

  Future<void> _locateMe(AppState app) async {
    final res = await currentLocation();
    if (!mounted) return;
    if (res.point == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(describeLocationProblem(res.problem!, app.isArabic))));
      return;
    }
    app.setDeviceLocation(res.point!);
    _map.move(res.point!, 13);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final providers = app.providers;
    if (providers.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: app.providersLoading
              ? const CircularProgressIndicator()
              : Text(lang == 'ar' ? 'لا يوجد أخصائيون متاحون' : 'No therapists available'),
        ),
      );
    }
    final sel = providers[selected.clamp(0, providers.length - 1)];
    final located = [
      for (var i = 0; i < providers.length; i++)
        if (providers[i].lat != null && providers[i].lng != null) (i, LatLng(providers[i].lat!, providers[i].lng!)),
    ];
    final origin = app.origin;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                KhutwaMap(
                  controller: _map,
                  fitPoints: [for (final (_, p) in located) p, ?origin],
                  // Clear of the header card on top and the locate button.
                  fitPadding: const EdgeInsets.fromLTRB(56, 110, 56, 70),
                  layers: [
                    MarkerLayer(
                      markers: [
                        if (origin != null)
                          Marker(point: origin, width: 22, height: 22, child: const MapDot(color: KColors.orange)),
                        for (final (i, point) in located)
                          Marker(
                            point: point,
                            width: 84,
                            height: 40,
                            child: Center(
                              child: MapPin(
                                priceLabel: localizeNumber(providers[i].price, lang),
                                selected: selected == i,
                                onTap: () => setState(() => selected = i),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'locate',
                    backgroundColor: KColors.bg,
                    foregroundColor: KColors.teal,
                    onPressed: () => _locateMe(app),
                    child: const Icon(Icons.my_location_rounded),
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
                                  lang == 'ar'
                                      ? '${localizeNumber(providers.length, lang)} أخصائي متاح'
                                      : '${providers.length} therapists available',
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
                        child: Text(
                          app.distanceTo(sel) == null
                              ? sel.area.pick(lang)
                              : '${localizeNumber(num.parse(app.distanceTo(sel)!.toStringAsFixed(1)), lang)} ${lang == 'ar' ? 'كم منك' : 'km away'}',
                          style: const TextStyle(color: KColors.teal, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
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
