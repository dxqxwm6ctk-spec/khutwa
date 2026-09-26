import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/colors.dart';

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
        backgroundColor: KColors.bg,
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
