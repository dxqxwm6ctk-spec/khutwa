import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

/// The provider (therapist) "me" / profile tab: identity card, language
/// toggle, settings rows, and auto-accept switch. Ported from
/// khutwa_provider's screens/me_screen.dart.
class ProviderMeScreen extends StatefulWidget {
  const ProviderMeScreen({super.key});

  @override
  State<ProviderMeScreen> createState() => _ProviderMeScreenState();
}

class _ProviderMeScreenState extends State<ProviderMeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (app.myProfile == null) app.loadMyProfile();
    });
  }

  Future<void> _setServiceArea(BuildContext context, AppState app) async {
    final ar = app.isArabic;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'تعيين موقعك الحالي كنقطة انطلاق؟' : 'Use your current location as your base?'),
        content: Text(ar
            ? 'يُستخدم لحساب المسافة للمرضى ولعرضك على الخريطة (بدقة تقريبية ~1 كم).'
            : 'Used for patient distances and the map (shown to patients rounded to ~1 km).'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'إلغاء' : 'Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ar ? 'تعيين' : 'Set')),
        ],
      ),
    );
    if (ok == true && await app.setServiceLocationHere()) {
      app.showToast(ar ? 'تم تحديث نقطة الانطلاق' : 'Base location updated');
    }
  }

  /// Settings-row subtitles from the therapist's own profile; '—' until it
  /// loads or when the field was never filled in.
  static String _rowMeta(Map<String, dynamic>? raw, String key, bool arabic) {
    if (raw == null) return '—';
    String str(String k) => (raw[k] as String?)?.trim() ?? '';
    final String value;
    switch (key) {
      case 'hours':
        value = str(arabic ? 'availabilityHoursAr' : 'availabilityHoursEn');
      case 'zone':
        final area = str(arabic ? 'areaAr' : 'areaEn');
        final km = (raw['serviceRadiusKm'] as num?)?.round();
        value = [
          if (km != null) arabic ? '$km كم' : '$km km',
          if (area.isNotEmpty) area,
        ].join(arabic ? ' من ' : ' from ');
      case 'spec':
        value = str(arabic ? 'specialtyAr' : 'specialtyEn');
      case 'license':
        final until = DateTime.tryParse(raw['licenseValidUntil'] as String? ?? '');
        final number = str('licenseNumber');
        value = [
          if (number.isNotEmpty) number,
          if (until != null) arabic ? 'سارية حتى ${until.year}' : 'Valid until ${until.year}',
        ].join(' — ');
      case 'bank':
        final bank = str('bankName');
        final last4 = str('bankAccountLast4');
        value = [if (bank.isNotEmpty) bank, if (last4.isNotEmpty) '••$last4'].join(' ');
      default:
        value = '';
    }
    return value.isEmpty ? '—' : value;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final arabic = app.isArabic;
    final profile = app.myProfile;
    final meRows = [
      (arabic ? 'و' : 'H', t.providerRowAvail, _rowMeta(app.myProfileRaw, 'hours', arabic)),
      (arabic ? 'ن' : 'Z', t.providerRowZone, _rowMeta(app.myProfileRaw, 'zone', arabic)),
      (arabic ? 'ت' : 'S', t.providerRowSpec, _rowMeta(app.myProfileRaw, 'spec', arabic)),
      (arabic ? 'ر' : 'L', t.providerRowLicense, _rowMeta(app.myProfileRaw, 'license', arabic)),
      (arabic ? 'ب' : 'B', t.providerRowBank, _rowMeta(app.myProfileRaw, 'bank', arabic)),
      (arabic ? 'م' : '?', t.providerRowHelp, t.providerRowHelpM),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
              child: Text(t.providerMyProfile, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: KColors.ink, borderRadius: BorderRadius.circular(22)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 58,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(18)),
                              child: Text(profile?.initials.pick(app.lang) ?? '', style: const TextStyle(color: KColors.bg, fontSize: 17, fontWeight: FontWeight.w600)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(profile?.name.pick(app.lang) ?? app.userName ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: KColors.bg)),
                                  const SizedBox(height: 4),
                                  Text(profile?.spec.pick(app.lang) ?? '', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.66), height: 1.5)),
                                ],
                              ),
                            ),
                            if (app.myVerified)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                              child: Text(t.providerVerified, style: const TextStyle(color: KColors.bg, fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Container(
                            padding: const EdgeInsets.only(top: 14),
                            decoration: BoxDecoration(border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.14)))),
                            child: Row(
                              children: [
                                _MeStat(value: profile == null ? '—' : profile.rating.toStringAsFixed(1), label: t.providerStatRating, color: KColors.providerGold),
                                _MeStat(value: profile == null ? '—' : '${profile.sessionsCount}', label: t.providerStatTotal, color: KColors.bg),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: KColors.cardBorderSoft))),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                                child: const Text('A', style: TextStyle(color: KColors.teal, fontSize: 13, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.providerLanguage, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 2),
                                    Text(t.providerLanguageMeta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(color: KColors.hoverBg, borderRadius: BorderRadius.circular(11)),
                                child: Row(
                                  children: [
                                    _LangChip(label: 'ع', selected: arabic, onTap: () => app.setLanguage('ar')),
                                    _LangChip(label: 'EN', selected: !arabic, onTap: () => app.setLanguage('en')),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < meRows.length; i++)
                          InkWell(
                            // Only the service area is editable from here (it
                            // uses the current location); the other rows are
                            // read-only until they get their own screens.
                            onTap: i == 1 ? () => _setServiceArea(context, app) : null,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: KColors.cardBorderSoft))),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                                    child: Text(meRows[i].$1, style: const TextStyle(color: KColors.teal, fontSize: 14, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 13),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(meRows[i].$2, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                        const SizedBox(height: 2),
                                        Text(meRows[i].$3, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                      ],
                                    ),
                                  ),
                                  if (i == 1) const Icon(Icons.my_location_rounded, size: 18, color: KColors.teal),
                                ],
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                                child: Text(arabic ? 'ق' : 'A', style: const TextStyle(color: KColors.teal, fontSize: 14, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(t.providerAutoAccept, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500)),
                                    const SizedBox(height: 2),
                                    Text(t.providerAutoAcceptMeta, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: KColors.mutedFaint)),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: app.toggleAutoAccept,
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 50,
                                  height: 30,
                                  padding: const EdgeInsets.all(3),
                                  alignment: app.autoAccept ? Alignment.centerLeft : Alignment.centerRight,
                                  decoration: BoxDecoration(
                                    color: app.autoAccept ? KColors.teal : KColors.trackOff,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Container(width: 24, height: 24, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(foregroundColor: KColors.error, side: const BorderSide(color: KColors.errorLine)),
                    onPressed: () async {
                      await app.logout();
                      if (!context.mounted) return;
                      context.go('/welcome');
                    },
                    child: Text(t.logout),
                  ),
                  const SizedBox(height: 10),
                  Center(child: Text(t.providerVersion, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w300, color: KColors.mutedFainter))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MeStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _MeStat({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w300, color: Colors.white.withValues(alpha: 0.6), height: 1.4)),
        ],
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _LangChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: selected ? KColors.teal : Colors.transparent, borderRadius: BorderRadius.circular(9)),
        child: Text(label, style: TextStyle(color: selected ? KColors.bg : KColors.muted, fontSize: 12.5, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
