import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../core/location.dart';
import '../state/app_state.dart';
import '../theme/colors.dart';
import 'khutwa_map.dart';

/// Bottom sheet for saving a new address: the patient drops the pin on the
/// map (or uses their current location) and types the building details.
/// The saved address becomes the booking's selected one.
Future<void> showAddAddressSheet(BuildContext context) async {
  final ar = pv.Provider.of<AppState>(context, listen: false).isArabic;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => const _AddAddressSheet(),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ar ? 'تم حفظ العنوان' : 'Address saved')));
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _title = TextEditingController();
  final _detail = TextEditingController();
  final _map = MapController();
  late LatLng _pin;

  /// Whether the pin reflects a real choice (panned, tapped or GPS) rather
  /// than the default centre — an unplaced pin would send the therapist to
  /// the wrong building.
  bool _placed = false;
  bool _locating = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final app = pv.Provider.of<AppState>(context, listen: false);
    _pin = app.origin ?? ammanCenter;
    // Start from where the patient is when we can find out quietly.
    WidgetsBinding.instance.addPostFrameCallback((_) => _useMyLocation(silent: true));
  }

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _useMyLocation({bool silent = false}) async {
    setState(() => _locating = true);
    final res = await currentLocation();
    if (!mounted) return;
    setState(() {
      _locating = false;
      if (res.point != null) {
        _pin = res.point!;
        _placed = true;
        _error = null;
        _map.move(_pin, 17);
      } else if (!silent) {
        _error = describeLocationProblem(res.problem!, pv.Provider.of<AppState>(context, listen: false).isArabic);
      }
    });
  }

  Future<void> _save(AppState app, bool ar) async {
    if (!_placed) {
      setState(() => _error = ar ? 'حرّك الخريطة حتى يكون الدبوس على مبناك' : 'Move the map so the pin is on your building');
      return;
    }
    if (_title.text.trim().isEmpty || _detail.text.trim().isEmpty) {
      setState(() => _error = ar ? 'أكمل اسم العنوان وتفاصيله' : 'Fill in the label and details');
      return;
    }
    setState(() => _saving = true);
    final ok = await app.addAddress(title: _title.text, detail: _detail.text, lat: _pin.latitude, lng: _pin.longitude);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final ar = app.isArabic;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(ar ? 'عنوان جديد' : 'New address', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              ar ? 'حرّك الخريطة حتى يكون الدبوس على المبنى' : 'Move the map until the pin sits on the building',
              style: const TextStyle(fontSize: 12.5, color: KColors.muted),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 230,
                child: Stack(
                  children: [
                    KhutwaMap(
                      controller: _map,
                      center: _pin,
                      zoom: _placed ? 17 : 13,
                      onMoved: (c) => setState(() {
                        _pin = c;
                        _placed = true;
                      }),
                      onTap: (p) {
                        _map.move(p, _map.camera.zoom);
                        setState(() {
                          _pin = p;
                          _placed = true;
                        });
                      },
                    ),
                    // The pin stays at the centre; the map moves under it.
                    const IgnorePointer(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 34),
                          child: Icon(Icons.location_on, size: 40, color: KColors.orange),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 10,
                      top: 10,
                      child: FloatingActionButton.small(
                        heroTag: 'address-locate',
                        backgroundColor: KColors.bg,
                        foregroundColor: KColors.teal,
                        onPressed: _locating ? null : _useMyLocation,
                        child: _locating
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.my_location_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextField(controller: _title, decoration: InputDecoration(hintText: ar ? 'الاسم (مثلاً: البيت)' : 'Label (e.g. Home)')),
            const SizedBox(height: 10),
            TextField(
              controller: _detail,
              maxLines: 2,
              decoration: InputDecoration(hintText: ar ? 'المنطقة، الشارع، العمارة، الطابق' : 'Area, street, building, floor'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(fontSize: 12.5, color: KColors.error)),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _saving ? null : () => _save(app, ar),
              child: Text(ar ? 'حفظ العنوان' : 'Save address'),
            ),
          ],
        ),
      ),
    );
  }
}
