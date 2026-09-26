import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/colors.dart';
import '../theme/tokens.dart';

/// Raster tile source. OpenStreetMap's public tile servers are fine for
/// development and light use, but their usage policy rules out heavy
/// commercial traffic — for production pass a provider's URL (MapTiler,
/// Stadia, a self-hosted server, …) with
/// `--dart-define=MAP_TILE_URL=https://…/{z}/{x}/{y}.png?key=…`.
const String mapTileUrl = String.fromEnvironment(
  'MAP_TILE_URL',
  defaultValue: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
);

/// Attribution shown on every map (the widget prefixes "©"); required by OpenStreetMap's licence and
/// by most commercial tile providers built on its data.
const String mapAttribution = String.fromEnvironment(
  'MAP_ATTRIBUTION',
  defaultValue: 'OpenStreetMap contributors',
);

/// Downtown Amman — the fallback centre when nothing better is known.
const LatLng ammanCenter = LatLng(31.9539, 35.9106);

/// A street map with the app's tile source and attribution, plus whatever
/// layers the caller adds on top (markers, polylines, …).
class KhutwaMap extends StatelessWidget {
  const KhutwaMap({
    super.key,
    this.controller,
    this.center = ammanCenter,
    this.zoom = 13,
    this.fitPoints,
    this.onTap,
    this.onMoved,
    this.layers = const [],
    this.interactive = true,
    this.fitPadding = const EdgeInsets.all(56),
  });

  /// Room kept around [fitPoints] — larger on sides covered by overlays.
  final EdgeInsets fitPadding;

  final MapController? controller;
  final LatLng center;
  final double zoom;

  /// When given (2+ points), the initial view fits all of them instead of
  /// using [center]/[zoom].
  final List<LatLng>? fitPoints;
  final void Function(LatLng point)? onTap;

  /// Called with the new centre whenever the user pans the map.
  final void Function(LatLng center)? onMoved;
  final List<Widget> layers;
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final fit = fitPoints != null && fitPoints!.length > 1
        ? CameraFit.coordinates(coordinates: fitPoints!, padding: fitPadding, maxZoom: 15)
        : null;
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: fitPoints?.length == 1 ? fitPoints!.first : center,
        initialZoom: zoom,
        initialCameraFit: fit,
        minZoom: 5,
        maxZoom: 18,
        backgroundColor: context.k.surfaceSunken,
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none,
        ),
        onTap: onTap == null ? null : (_, point) => onTap!(point),
        onPositionChanged: onMoved == null
            ? null
            : (camera, hasGesture) {
                if (hasGesture) onMoved!(camera.center);
              },
      ),
      children: [
        TileLayer(
          urlTemplate: mapTileUrl,
          userAgentPackageName: 'com.khutwa.khutwa_physio',
          maxNativeZoom: 19,
        ),
        ...layers,
        const SimpleAttributionWidget(source: Text(mapAttribution, style: TextStyle(fontSize: 10))),
      ],
    );
  }
}

/// A round "you are here"/visit-address dot.
class MapDot extends StatelessWidget {
  const MapDot({super.key, this.color = KColors.orange, this.icon});

  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 6)],
      ),
      child: icon == null ? null : Icon(icon, size: 14, color: Colors.white),
    );
  }
}

/// A therapist's price pin: a pill showing the JOD price. The selected pin
/// is `accent` filled and also shows the therapist's first name.
class KPricePin extends StatelessWidget {
  const KPricePin({super.key, required this.price, required this.selected, required this.onTap, this.name});

  final String price;
  final String? name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Semantics(
      button: true,
      selected: selected,
      label: name == null ? price : '$name, $price',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: KMotion.state,
          curve: KMotion.curve,
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: selected ? 8 : 6),
          decoration: BoxDecoration(
            color: selected ? k.accent : k.surface,
            borderRadius: BorderRadius.circular(KRadius.pill),
            border: Border.all(color: selected ? k.accent : k.line),
            boxShadow: KShadow.e1,
          ),
          child: Text(
            selected && name != null ? '$price · $name' : price,
            maxLines: 1,
            style: TextStyle(
              fontSize: selected ? 15 : 14,
              fontWeight: FontWeight.w600,
              color: selected ? k.onAccent : k.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// A live-location dot in `info`, with the pulsing 15% halo.
class KLiveDot extends StatefulWidget {
  const KLiveDot({super.key, this.size = 16});

  final double size;

  @override
  State<KLiveDot> createState() => _KLiveDotState();
}

class _KLiveDotState extends State<KLiveDot> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final halo = reduceMotion ? 8.0 : 8.0 * (0.5 + 0.5 * (1 - (_pulse.value - .5).abs() * 2));
        return Container(
          width: widget.size + 16,
          height: widget.size + 16,
          alignment: Alignment.center,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: k.info,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [BoxShadow(color: k.info.withValues(alpha: .15), spreadRadius: halo)],
            ),
          ),
        );
      },
    );
  }
}
