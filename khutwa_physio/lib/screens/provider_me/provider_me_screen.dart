import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../core/format.dart';
import '../../core/links.dart';
import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../widgets/therapist_photo_card.dart';
import '../../widgets/delete_account.dart';
import '../../theme/tokens.dart';
import '../../widgets/k_ui.dart';

/// 26 Profile (therapist): photo, name, verified badge, rating and home
/// sessions; the auto-accept switch; profile rows (hours, specialties,
/// service area, licence, bank); help, language and log out. 26b confirms
/// updating the base location.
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

  /// Lets the therapist set their session fee; bookings already made keep
  /// the fee they were made at.
  Future<void> _editPrice(AppState app, int current) async {
    final ar = app.isArabic;
    final controller = TextEditingController(text: current > 0 ? '$current' : '');
    final price = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          final value = int.tryParse(controller.text.trim());
          final valid = value != null && value >= 5 && value <= 200;
          return AlertDialog(
            title: Text(ar ? 'سعر الجلسة' : 'Session price'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                  onChanged: (_) => setLocal(() {}),
                  decoration: InputDecoration(
                    suffixText: currency(ar),
                    helperText: ar ? 'بين 5 و200 ${currency(ar)}' : 'Between 5 and 200 ${currency(ar)}',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  ar
                      ? 'يُطبَّق على الحجوزات الجديدة فقط؛ الحجوزات الحالية تبقى بسعرها. تُضاف رسوم التنقل للزيارات المنزلية تلقائياً.'
                      : 'Applies to new bookings only; existing bookings keep their price. Travel fees for home visits are added automatically.',
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(ar ? 'إلغاء' : 'Cancel')),
              TextButton(onPressed: valid ? () => Navigator.of(ctx).pop(value) : null, child: Text(ar ? 'حفظ' : 'Save')),
            ],
          );
        },
      ),
    );
    if (price == null || price == current || !mounted) return;
    if (await app.setMyPrice(price) && mounted) {
      showKToast(context, ar ? 'تم تحديث سعر الجلسة' : 'Session price updated');
    }
  }

  Future<void> _updateBase(AppState app) async {
    final t = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.updateBaseTitle, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(t.updateBaseBody, style: TextStyle(fontSize: 16, color: ctx.k.ink2, height: 1.6)),
              const SizedBox(height: 20),
              FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(t.useMyLocation)),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: ctx.k.ink, minimumSize: const Size.fromHeight(48)),
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(t.cancelAction),
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true && await app.setServiceLocationHere()) app.showToast(t.baseUpdated);
  }

  /// A profile field for a row's meta, '' until it loads or when empty.
  static String _meta(Map<String, dynamic>? raw, String key, bool ar) {
    if (raw == null) return '';
    String str(String k) => (raw[k] as String?)?.trim() ?? '';
    return switch (key) {
      'hours' => str(ar ? 'availabilityHoursAr' : 'availabilityHoursEn'),
      'spec' => str(ar ? 'specialtyAr' : 'specialtyEn'),
      'zone' => (raw['serviceRadiusKm'] as num?) == null ? '' : '${(raw['serviceRadiusKm'] as num).round()} ${ar ? 'كم' : 'km'}',
      'bank' => [str('bankName'), if (str('bankAccountLast4').isNotEmpty) '••${str('bankAccountLast4')}'].where((s) => s.isNotEmpty).join(' '),
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final k = context.k;
    final ar = app.isArabic;
    final p = app.myProfile;
    final raw = app.myProfileRaw;
    final name = p?.name.pick(app.lang) ?? app.userName ?? '';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(KSpace.screen, 16, KSpace.screen, 24),
          children: [
            Row(
              children: [
                KAvatar(initials: initialsOf(name), size: 64, photoUrl: app.myPhotoUrl),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(name, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: k.ink))),
                          if (app.myVerified) ...[
                            const SizedBox(width: 6),
                            Icon(TablerIcons.rosette_discount_check, size: 20, color: k.accent),
                          ],
                        ],
                      ),
                      if (p != null)
                        Row(
                          children: [
                            Icon(TablerIcons.star_filled, size: 14, color: k.clay),
                            const SizedBox(width: 4),
                            Text(
                              '${p.rating.toStringAsFixed(1)} (${p.reviewCount}) · ${t.homeSessionsCount(p.sessionsCount)}',
                              style: TextStyle(fontSize: 14, color: k.ink2),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const TherapistPhotoCard(),
            const SizedBox(height: 16),
            KCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.autoAcceptTitle, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: k.ink)),
                        Text(t.autoAcceptMeta, style: TextStyle(fontSize: 14, color: k.ink2)),
                      ],
                    ),
                  ),
                  Switch(value: app.autoAccept, onChanged: (_) => app.toggleAutoAccept()),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Group(
              children: [
                _Row(icon: TablerIcons.clock, label: t.rowHours, meta: _meta(raw, 'hours', ar)),
                _Row(icon: TablerIcons.stethoscope, label: t.rowSpecs, meta: _meta(raw, 'spec', ar)),
                _Row(
                  icon: TablerIcons.cash,
                  label: ar ? 'سعر الجلسة' : 'Session price',
                  meta: (raw?['price'] as num?) == null ? '' : '${(raw!['price'] as num).round()} ${currency(ar)}',
                  onTap: raw == null ? null : () => _editPrice(app, (raw['price'] as num?)?.round() ?? 0),
                ),
                _Row(icon: TablerIcons.map_pin, label: t.rowZone, meta: _meta(raw, 'zone', ar), onTap: () => _updateBase(app)),
                _Row(
                  icon: TablerIcons.certificate,
                  label: t.rowLicense,
                  meta: app.myVerified ? t.licenseVerified : t.licensePending,
                  metaColor: app.myVerified ? k.accentStrong : k.warning,
                  onTap: () => context.push('/provider/documents'),
                ),
                _Row(icon: TablerIcons.building_bank, label: t.rowBank, meta: _meta(raw, 'bank', ar)),
              ],
            ),
            const SizedBox(height: 16),
            _Group(
              children: [
                _Row(icon: TablerIcons.headset, label: t.supportChatRow, onTap: () => context.push('/support')),
                _Row(icon: TablerIcons.brand_whatsapp, label: t.helpRow, subtitle: t.helpMeta, onTap: () => openWhatsapp(app.supportWhatsapp)),
                _Row(icon: TablerIcons.language, label: t.language, meta: t.langName, onTap: () => app.setLanguage(ar ? 'en' : 'ar')),
                _Row(
                  icon: TablerIcons.moon_stars,
                  label: t.theme,
                  meta: switch (app.themeMode) {
                    ThemeMode.light => t.themeLight,
                    ThemeMode.dark => t.themeDark,
                    ThemeMode.system => t.themeSystem,
                  },
                  onTap: () => app.setThemeMode(switch (app.themeMode) {
                    ThemeMode.light => ThemeMode.dark,
                    ThemeMode.dark => ThemeMode.system,
                    ThemeMode.system => ThemeMode.light,
                  }),
                ),
                _Row(
                  icon: TablerIcons.logout,
                  label: t.logout,
                  destructive: true,
                  onTap: () async {
                    await app.logout();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastLoggedOut)));
                    context.go('/welcome');
                  },
                ),
                _Row(
                  icon: TablerIcons.trash,
                  label: t.deleteAccount,
                  destructive: true,
                  onTap: () => confirmAndDeleteAccount(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: k.surface, borderRadius: BorderRadius.circular(KRadius.lg), border: Border.all(color: k.line)),
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) Divider(color: k.line, height: 1),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// A 56px row: a 22px icon, the label (and optional subtitle), trailing
/// meta, and a chevron when it opens something.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    this.meta = '',
    this.metaColor,
    this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final String meta;
  final Color? metaColor;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final k = context.k;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 22, color: destructive ? k.error : k.ink2),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 16, color: destructive ? k.error : k.ink)),
                  if (subtitle != null) Text(subtitle!, style: TextStyle(fontSize: 13, color: k.ink2)),
                ],
              ),
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(width: 8),
              // The label gets the room; a long value is cut short instead.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
                child: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 14, color: metaColor ?? k.ink3)),
              ),
            ],
            if (onTap != null && !destructive) ...[
              const SizedBox(width: 8),
              Icon(kForwardIcon(context), size: 18, color: k.ink3),
            ],
          ],
        ),
      ),
    );
  }
}
