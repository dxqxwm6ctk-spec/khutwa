import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart' as pv;

import '../core/location.dart';
import '../state/app_state.dart';
import '../theme/tokens.dart';
import 'k_ui.dart';
import 'khutwa_map.dart';

/// 09 Add address: the map fills the screen with a fixed centre pin (the
/// map moves under it), a hint pill, "Locate me", and a sheet with label
/// chips and the area / street / building / floor fields. The saved
/// address becomes the booking's selected one.
Future<void> showAddAddressSheet(BuildContext context) async {
  final ar = pv.Provider.of<AppState>(context, listen: false).isArabic;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: false,
    backgroundColor: Colors.transparent,
    showDragHandle: false,
    sheetAnimationStyle: const AnimationStyle(duration: KMotion.sheet, reverseDuration: KMotion.state),
    builder: (ctx) => const _AddAddressSheet(),
  );
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ar ? 'تم حفظ العنوان' : 'Address saved')));
  }
}

enum _Label { home, work, other }

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _customLabel = TextEditingController();
  final _area = TextEditingController();
  final _street = TextEditingController();
  final _building = TextEditingController();
  final _floor = TextEditingController();
  final _map = MapController();
  late LatLng _pin;
  _Label _label = _Label.home;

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
    for (final c in [_customLabel, _area, _street, _building, _floor]) {
      c.dispose();
    }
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

  String _title(bool ar) => switch (_label) {
        _Label.home => ar ? 'المنزل' : 'Home',
        _Label.work => ar ? 'العمل' : 'Work',
        _Label.other => _customLabel.text.trim(),
      };

  /// "Khalda, Wasfi Al-Tal St, building 14, floor 3".
  String _detail(bool ar) {
    final parts = [
      _area.text.trim(),
      _street.text.trim(),
      if (_building.text.trim().isNotEmpty) '${ar ? 'بناية' : 'building'} ${_building.text.trim()}',
      if (_floor.text.trim().isNotEmpty) '${ar ? 'ط' : 'floor '}${_floor.text.trim()}',
    ].where((s) => s.isNotEmpty);
    return parts.join(ar ? '، ' : ', ');
  }

  Future<void> _save(AppState app, bool ar) async {
    if (!_placed) {
      setState(() => _error = ar ? 'حرّك الخريطة ليكون الدبوس على بنايتك' : 'Move the map so the pin is on your building');
      return;
    }
    if (_title(ar).isEmpty || _area.text.trim().isEmpty || _street.text.trim().isEmpty) {
      setState(() => _error = ar ? 'أكمل اسم العنوان والمنطقة والشارع' : 'Fill in the label, area and street');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    final ok = await app.addAddress(title: _title(ar), detail: _detail(ar), lat: _pin.latitude, lng: _pin.longitude);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final app = pv.Provider.of<AppState>(context, listen: false);
    final k = context.k;
    final ar = app.isArabic;
    final height = MediaQuery.sizeOf(context).height;

    return SizedBox(
      height: height,
      child: Column(
        children: [
          Expanded(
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
                IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 44),
                      child: Icon(TablerIcons.map_pin_filled, size: 48, color: k.accent),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _MapPill(
                              onTap: () => Navigator.of(context).pop(),
                              icon: kBackIcon(context),
                              label: null,
                              tooltip: ar ? 'رجوع' : 'Back',
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 44),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(color: k.ink, borderRadius: BorderRadius.circular(KRadius.pill)),
                                child: Row(
                                  children: [
                                    Icon(TablerIcons.hand_finger, size: 18, color: k.bg),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        ar ? 'حرّك الخريطة ليكون الدبوس على بنايتك' : 'Move the map so the pin is on your building',
                                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: k.bg),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _MapPill(
                            onTap: _locating ? null : _useMyLocation,
                            icon: TablerIcons.current_location,
                            label: ar ? 'حدّد موقعي' : 'Locate me',
                            busy: _locating,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: k.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(KRadius.sheet)),
              boxShadow: KShadow.e2,
            ),
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(ar ? 'عنوان جديد' : 'New address', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (l, icon, label) in [
                          (_Label.home, TablerIcons.home, ar ? 'المنزل' : 'Home'),
                          (_Label.work, TablerIcons.briefcase, ar ? 'العمل' : 'Work'),
                          (_Label.other, null, ar ? 'آخر' : 'Other'),
                        ])
                          KChoiceChip(
                            icon: icon,
                            label: label,
                            selected: _label == l,
                            onTap: () => setState(() => _label = l),
                          ),
                      ],
                    ),
                    if (_label == _Label.other) ...[
                      const SizedBox(height: 14),
                      KField(label: ar ? 'اسم العنوان' : 'Label', controller: _customLabel, hint: ar ? 'مثلاً: بيت أمي' : "e.g. Mum's place"),
                    ],
                    const SizedBox(height: 14),
                    KField(label: ar ? 'المنطقة' : 'Area', controller: _area, textInputAction: TextInputAction.next),
                    const SizedBox(height: 12),
                    KField(label: ar ? 'الشارع' : 'Street', controller: _street, textInputAction: TextInputAction.next),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: KField(
                            label: ar ? 'البناية' : 'Building',
                            controller: _building,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: KField(label: ar ? 'الطابق' : 'Floor', controller: _floor, keyboardType: TextInputType.number),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(TablerIcons.alert_circle, size: 16, color: k.error),
                          const SizedBox(width: 6),
                          Expanded(child: Text(_error!, style: TextStyle(fontSize: 14, color: k.error))),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    KPrimaryButton(
                      label: ar ? 'حفظ العنوان' : 'Save address',
                      loading: _saving,
                      onPressed: () => _save(app, ar),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPill extends StatelessWidget {
  const _MapPill({required this.onTap, required this.icon, required this.label, this.busy = false, this.tooltip});

  final VoidCallback? onTap;
  final IconData icon;
  final String? label;
  final bool busy;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    final pill = Container(
      height: 44,
      constraints: const BoxConstraints(minWidth: 44),
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.pill), boxShadow: KShadow.e1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label == null ? 10 : 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (busy)
                  SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: k.accent))
                else
                  Icon(icon, size: 20, color: label == null ? k.ink : k.accent),
                if (label != null) ...[
                  const SizedBox(width: 8),
                  Text(label!, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip!, child: pill);
  }
}
