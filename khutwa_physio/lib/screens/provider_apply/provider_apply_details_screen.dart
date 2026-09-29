import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';
import '../../widgets/specialties.dart';

/// Step 1 of the application: what patients will see on the profile, plus
/// the licence the team checks against the uploaded papers. Read-only once
/// the application has been sent.
class ProviderApplyDetailsScreen extends StatefulWidget {
  const ProviderApplyDetailsScreen({super.key});

  @override
  State<ProviderApplyDetailsScreen> createState() => _ProviderApplyDetailsScreenState();
}

class _ProviderApplyDetailsScreenState extends State<ProviderApplyDetailsScreen> {
  final _name = TextEditingController();
  final _specialty = TextEditingController();
  final _bio = TextEditingController();
  final _experience = TextEditingController();
  final _price = TextEditingController();
  final _license = TextEditingController();
  String? _gender;
  String? _category;
  String? _area;
  DateTime? _licenseUntil;
  bool _loaded = false;
  bool _saving = false;
  bool _showErrors = false;

  AppState get _app => pv.Provider.of<AppState>(context, listen: false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([_app.loadMyProfile(), if (_app.application == null) _app.loadApplication()]);
      if (mounted) _fill();
    });
  }

  /// Prefills from the saved profile. A fresh sign-up has placeholders
  /// (no specialty, gender MALE, price 0), which are left blank.
  void _fill() {
    final p = _app.myProfileRaw;
    final saved = (p?['specialtyAr'] as String? ?? '').isNotEmpty;
    final name = (p?['user'] as Map?)?['name'] as String? ?? _app.userName ?? '';
    setState(() {
      _name.text = name == 'Khutwa User' ? '' : name;
      if (saved) {
        _gender = p!['gender'] as String?;
        _category = p['category'] as String?;
        _specialty.text = p['specialtyAr'] as String? ?? '';
        _bio.text = p['bioAr'] as String? ?? '';
        _experience.text = '${p['experienceYears'] ?? ''}';
        final price = p['price'] as int? ?? 0;
        _price.text = price > 0 ? '$price' : '';
        _area = (p['areaAr'] as String?)?.isNotEmpty == true ? p['areaAr'] as String : null;
        _license.text = p['licenseNumber'] as String? ?? '';
        _licenseUntil = DateTime.tryParse(p['licenseValidUntil'] as String? ?? '')?.toLocal();
      }
      _loaded = true;
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _specialty, _bio, _experience, _price, _license]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Field errors, keyed by field; empty when the form can be saved.
  Map<String, String> _errors(AppLocalizations t) {
    final e = <String, String>{};
    if (_name.text.trim().length < 3) e['name'] = t.applyNameShort;
    if (_gender == null) e['gender'] = t.applyRequired;
    if (_category == null) e['category'] = t.applyRequired;
    if (_specialty.text.trim().length < 3) e['specialty'] = t.applyRequired;
    if (_bio.text.trim().length < 20) e['bio'] = t.applyBioShort;
    final years = int.tryParse(_experience.text.trim());
    if (years == null || years < 0 || years > 50) e['experience'] = t.applyExperienceRange;
    final price = int.tryParse(_price.text.trim());
    if (price == null || price < 5 || price > 200) e['price'] = t.applyPriceRange;
    if (_area == null) e['area'] = t.applyRequired;
    if (!_cupping) {
      if (_license.text.trim().length < 3) e['license'] = t.applyRequired;
      if (_licenseUntil == null) {
        e['licenseUntil'] = t.applyRequired;
      } else if (!_licenseUntil!.isAfter(DateTime.now())) {
        e['licenseUntil'] = t.applyLicenseExpired;
      }
    }
    return e;
  }

  /// Dry cupping practitioners have no Ministry of Health licence; the
  /// team checks their training certificate instead (see the documents step).
  bool get _cupping => _category == kCupping;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _licenseUntil ?? now.add(const Duration(days: 365)),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _licenseUntil = picked);
  }

  Future<void> _save() async {
    final t = AppLocalizations.of(context)!;
    if (_errors(t).isNotEmpty) {
      setState(() => _showErrors = true);
      return;
    }
    setState(() => _saving = true);
    final d = _licenseUntil;
    final ok = await _app.saveApplication({
      'name': _name.text.trim(),
      'gender': _gender,
      'category': _category,
      'specialtyAr': _specialty.text.trim(),
      'bioAr': _bio.text.trim(),
      'experienceYears': int.parse(_experience.text.trim()),
      'price': int.parse(_price.text.trim()),
      'area': _area,
      if (!_cupping) ...{
        'licenseNumber': _license.text.trim(),
        // End of that day in UTC, so the licence counts as valid through it.
        'licenseValidUntil': DateTime.utc(d!.year, d.month, d.day, 23, 59).toIso8601String(),
      },
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      showKToast(context, t.applySaved);
      context.canPop() ? context.pop() : context.go('/provider/apply');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final editable = app.application?['editable'] as bool? ?? false;
    final zones = [for (final z in (app.application?['zones'] as List? ?? const [])) z as Map<String, dynamic>];
    final errors = _showErrors ? _errors(t) : const <String, String>{};

    Widget label(String text, [String? error]) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: k.ink)),
              if (error != null) ...[
                const SizedBox(width: 8),
                Text(error, style: TextStyle(fontSize: 13, color: k.error)),
              ],
            ],
          ),
        );

    Widget field(String key, String title, TextEditingController c, {String? hint, int maxLines = 1, TextInputType? type, int? maxLength}) =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            label(title),
            TextField(
              controller: c,
              enabled: editable,
              maxLines: maxLines,
              maxLength: maxLength,
              keyboardType: type,
              inputFormatters: type == TextInputType.number ? [FilteringTextInputFormatter.digitsOnly] : null,
              onChanged: (_) {
                if (_showErrors) setState(() {});
              },
              style: TextStyle(fontSize: 16, color: k.ink),
              decoration: InputDecoration(hintText: hint, errorText: errors[key], errorMaxLines: 2, counterText: ''),
            ),
          ],
        );

    return Scaffold(
      appBar: KTopBar(
        title: t.applyDetailsTitle,
        onBack: () => context.canPop() ? context.pop() : context.go('/provider/apply'),
      ),
      body: !_loaded
          ? ListView(padding: const EdgeInsets.all(KSpace.screen), children: const [KSkeleton(height: 400)])
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(KSpace.screen, 8, KSpace.screen, 32),
                    children: [
                      if (!editable) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: k.infoSoft, borderRadius: BorderRadius.circular(KRadius.md)),
                          child: Row(
                            children: [
                              Icon(TablerIcons.lock, size: 18, color: k.info),
                              const SizedBox(width: 8),
                              Expanded(child: Text(t.applyLocked, style: TextStyle(fontSize: 14, color: k.ink))),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      field('name', t.applyFullName, _name, hint: t.applyFullNameHint, maxLength: 60),
                      const SizedBox(height: 20),
                      label(t.applyGender, errors['gender']),
                      KSegmented<String?>(
                        expand: true,
                        segments: [('MALE', t.applyMale), ('FEMALE', t.applyFemale)],
                        selected: _gender,
                        onChanged: editable ? (v) => setState(() => _gender = v) : (_) {},
                      ),
                      const SizedBox(height: 20),
                      label(t.applyCategory, errors['category']),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (id, name, icon) in kSpecialties)
                            KChoiceChip(
                              label: name.pick(ar ? 'ar' : 'en'),
                              icon: icon,
                              selected: _category == id,
                              onTap: editable ? () => setState(() => _category = id) : () {},
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      field('specialty', t.applySpecialty, _specialty, hint: t.applySpecialtyHint, maxLength: 60),
                      const SizedBox(height: 20),
                      field('bio', t.applyBio, _bio, hint: t.applyBioHint, maxLines: 4, maxLength: 600),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: field('experience', t.applyExperience, _experience, type: TextInputType.number, maxLength: 2)),
                          const SizedBox(width: 12),
                          Expanded(child: field('price', t.applyPrice, _price, hint: t.applyPriceHint, type: TextInputType.number, maxLength: 3)),
                        ],
                      ),
                      const SizedBox(height: 20),
                      label(t.applyArea, errors['area']),
                      if (zones.isEmpty)
                        Text(t.applyAreaEmpty, style: TextStyle(fontSize: 14, color: k.ink2))
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final z in zones)
                              KChoiceChip(
                                label: (ar ? z['nameAr'] : z['nameEn']) as String,
                                selected: _area == z['nameAr'],
                                onTap: editable ? () => setState(() => _area = z['nameAr'] as String) : () {},
                              ),
                          ],
                        ),
                      const SizedBox(height: 20),
                      if (_cupping)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: k.warning.withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            ar
                                ? 'الحجامة الجافة لا تحتاج رقم ترخيص من وزارة الصحة. بدلاً منه ارفع شهادة دورة الحجامة مع الهوية وشهادة عدم المحكومية في خطوة المستندات. يظهر ملفك للمرضى مع توضيح أنك غير مرخّص من وزارة الصحة. المسموح: الحجامة الجافة فقط، بدون أي تشريط أو سحب دم. بتقديم الخدمة عبر خِطوة تتحمّل وحدك المسؤولية الكاملة عن عملك، وخِطوة غير مسؤولة عن الخدمة التي تقدّمها.'
                                : "Dry cupping doesn't need a Ministry of Health licence number. Instead, upload your cupping course certificate with your ID and criminal-record clearance in the documents step. Patients will see that you're not licensed by the Ministry of Health. Dry cupping only — no cuts or drawing blood. By offering your service through Khutwa you alone bear full responsibility for your work; Khutwa isn't responsible for the service you provide.",
                            style: TextStyle(fontSize: 13, height: 1.6, color: k.ink),
                          ),
                        )
                      else ...[
                        field('license', t.applyLicenseNumber, _license, maxLength: 40),
                        const SizedBox(height: 20),
                        label(t.applyLicenseExpiry, errors['licenseUntil']),
                        OutlinedButton.icon(
                          onPressed: editable ? _pickDate : null,
                          style: OutlinedButton.styleFrom(
                            alignment: AlignmentDirectional.centerStart,
                            minimumSize: const Size.fromHeight(52),
                            side: BorderSide(color: errors['licenseUntil'] != null ? k.error : k.lineStrong),
                          ),
                          icon: const Icon(TablerIcons.calendar, size: 20),
                          label: Text(
                            _licenseUntil == null ? t.applyPickDate : '${dayMonth(_licenseUntil!, ar)} ${_licenseUntil!.year}',
                            style: TextStyle(color: _licenseUntil == null ? k.ink3 : k.ink),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (editable)
                  KStickyBar(
                    action: KPrimaryButton(label: t.applySave, loading: _saving, onPressed: _save),
                  ),
              ],
            ),
    );
  }
}
