import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/location.dart';
import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/khutwa_map.dart';

/// 06 Map: a full-bleed map with price pins, the search summary and a list
/// toggle on top, a locate button, and the selected therapist in a card at
/// the bottom. 06b is the card shown when no therapist is on the map.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  int selected = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.providers.isEmpty) app.loadProviders();
    });
  }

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

  void _backToList() => context.canPop() ? context.pop() : context.go('/search');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final lang = app.lang;
    final ar = app.isArabic;
    final providers = app.providers;
    final located = [
      for (var i = 0; i < providers.length; i++)
        if (providers[i].lat != null && providers[i].lng != null) (i, LatLng(providers[i].lat!, providers[i].lng!)),
    ];
    final origin = app.origin;
    final sel = located.isEmpty ? null : providers[selected.clamp(0, providers.length - 1)];

    return Scaffold(
      body: Stack(
        children: [
          KhutwaMap(
            controller: _map,
            fitPoints: [for (final (_, p) in located) p, ?origin],
            // Clear of the search bar on top and the therapist card below.
            fitPadding: const EdgeInsets.fromLTRB(48, 120, 48, 220),
            layers: [
              MarkerLayer(
                markers: [
                  if (origin != null) Marker(point: origin, width: 32, height: 32, child: const KLiveDot()),
                  for (final (i, point) in located)
                    Marker(
                      point: point,
                      width: 150,
                      height: 40,
                      child: Center(
                        child: KPricePin(
                          price: localizeNumber(providers[i].price, lang),
                          name: firstNameOf(providers[i].name.pick(lang)),
                          selected: selected == i,
                          onTap: () => setState(() => selected = i),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              // The bottom inset keeps the map attribution visible.
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Floating(
                          onTap: _backToList,
                          child: Row(
                            children: [
                              Icon(TablerIcons.search, size: 20, color: k.ink2),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  providers.isEmpty && app.providersLoading ? '…' : t.therapistCount(located.length),
                                  style: TextStyle(fontSize: 16, color: k.ink),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Tooltip(
                        message: t.showList,
                        child: _Floating(
                          width: 48,
                          onTap: _backToList,
                          child: Icon(TablerIcons.list, size: 22, color: k.ink),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Tooltip(
                      message: t.locateMe,
                      child: _Floating(
                        width: 48,
                        circle: true,
                        onTap: () => _locateMe(app),
                        child: Icon(TablerIcons.current_location, size: 22, color: k.ink),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (sel != null)
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          KTherapistRow(
                            initials: sel.initials.pick(lang),
                            photoUrl: sel.photoUrl,
                            unlicensed: !sel.mohLicensed,
                            student: sel.isStudent,
                            name: sel.name.pick(lang),
                            specialty: sel.spec.pick(lang),
                            rating: sel.rating.toStringAsFixed(1),
                            price: localizeNumber(sel.price, lang),
                            distance: app.distanceTo(sel) == null
                                ? null
                                : '${app.distanceTo(sel)!.toStringAsFixed(1)} ${ar ? 'كم' : 'km'}',
                            nextAvailable: sel.next.pick(lang),
                            inlineSpecialty: true,
                            divider: false,
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: () {
                              app.selectProvider(sel.id);
                              context.push('/physio/${sel.id}');
                            },
                            child: Text(t.viewProfile),
                          ),
                        ],
                      ),
                    )
                  else if (!app.providersLoading)
                    _Card(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(t.mapEmptyTitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: k.ink)),
                          const SizedBox(height: 6),
                          Text(t.mapEmptyBody, style: TextStyle(fontSize: 15, color: k.ink2, height: 1.55)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                  onPressed: () => context.go('/search'),
                                  child: Text(t.onlineSessionCta),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                                  onPressed: () {
                                    final cam = _map.camera;
                                    _map.move(cam.center, (cam.zoom - 2).clamp(5, 18));
                                  },
                                  child: Text(t.widenSearch),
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
          ),
        ],
      ),
    );
  }
}

/// A floating control over the map: `surface`, radius 10 (or round), e1.
class _Floating extends StatelessWidget {
  const _Floating({required this.child, required this.onTap, this.width, this.circle = false});

  final Widget child;
  final VoidCallback onTap;
  final double? width;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final radius = BorderRadius.circular(circle ? 48 : KRadius.md);
    return Container(
      width: width,
      height: 48,
      decoration: BoxDecoration(color: k.surface, borderRadius: radius, boxShadow: KShadow.e1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width == null ? 14 : 0),
            child: width == null ? child : Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), boxShadow: KShadow.e1),
      child: child,
    );
  }
}
