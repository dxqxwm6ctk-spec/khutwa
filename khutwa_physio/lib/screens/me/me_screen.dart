import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/address_sheet.dart';

class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => _MeScreenState();
}

class _MeScreenState extends State<MeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      if (!app.isLoggedIn) return;
      app.loadAddresses();
      app.loadFamilyMembers();
      app.loadBookings();
      app.loadExerciseProgram();
    });
  }

  Future<void> _editName(BuildContext context, AppState app, bool ar) async {
    final controller = TextEditingController(text: app.hasDefaultName ? '' : app.userName);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'اسمك' : 'Your name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: ar ? 'الاسم الكامل' : 'Full name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(ar ? 'إلغاء' : 'Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(ar ? 'حفظ' : 'Save')),
        ],
      ),
    );
    final name = controller.text.trim();
    controller.dispose();
    if (ok == true && name.length >= 2) await app.updateName(name);
  }

  void _showAddresses(BuildContext context, AppState app, bool ar) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => pv.Consumer<AppState>(
        builder: (ctx, app, _) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(20),
            children: [
              Text(ar ? 'عناويني' : 'My addresses', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              if (app.addresses.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(ar ? 'لا توجد عناوين محفوظة' : 'No saved addresses', style: const TextStyle(color: KColors.muted)),
                ),
              for (final a in app.addresses)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.title.pick(app.lang), style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(a.detail.pick(app.lang)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: KColors.mutedFaint),
                    onPressed: () => app.deleteAddress(a.id),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => showAddAddressSheet(ctx),
                icon: const Icon(Icons.add_location_alt_outlined, size: 18),
                label: Text(ar ? 'إضافة عنوان' : 'Add address'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';

    if (!app.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(t.myProfile)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(ar ? 'سجّل دخولك لحجز الجلسات وحفظ عناوينك' : 'Sign in to book sessions and save your addresses',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, color: KColors.muted, height: 1.6)),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => context.go('/role'), child: Text(ar ? 'تسجيل الدخول' : 'Sign in')),
              ],
            ),
          ),
        ),
      );
    }

    final addressCount = app.addresses.length;
    final familyCount = app.familyMembers.length;
    final bookingCount = app.upcomingBookings.length + app.pastBookings.length;
    final rows = [
      (Icons.place_outlined, t.myAddresses,
          addressCount == 0 ? (ar ? 'أضف عنوانك' : 'Add your address') : (ar ? '${localizeNumber(addressCount, lang)} عنوان محفوظ' : '$addressCount saved'),
          () => _showAddresses(context, app, ar)),
      (Icons.credit_card_outlined, t.paymentMethods, ar ? 'الدفع نقداً عند الوصول' : 'Cash on arrival', null),
      (Icons.family_restroom_outlined, t.family,
          familyCount == 0 ? (ar ? 'احجز لأحد من عائلتك' : 'Book for someone in your family') : (ar ? '${localizeNumber(familyCount, lang)} فرد' : '$familyCount members'),
          () => context.push('/family')),
      (Icons.history_rounded, t.sessionHistory, ar ? '${localizeNumber(bookingCount, lang)} حجز' : '$bookingCount bookings', () => context.go('/bookings')),
    ];
    final name = app.hasDefaultName ? (ar ? 'أضف اسمك' : 'Add your name') : app.userName!;
    final initials = app.hasDefaultName || name.isEmpty ? '?' : name.trim().substring(0, 1);
    final exTotal = app.exercisesCatalog.length;
    final exDone = app.exercisesDoneToday.length;

    return Scaffold(
      appBar: AppBar(title: Text(t.myProfile)),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(color: KColors.ink, borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(18)),
                  alignment: Alignment.center,
                  child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
                      const SizedBox(height: 3),
                      Text(app.userPhone ?? '', textDirection: TextDirection.ltr, style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editName(context, app, ar),
                  icon: const Icon(Icons.edit_outlined, color: Colors.white70, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Material(
            color: KColors.orangeTint,
            borderRadius: BorderRadius.circular(22),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => context.push('/program'),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.orangeBorder)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(t.exerciseProgram, style: const TextStyle(color: KColors.orangeTextDark, fontWeight: FontWeight.w700, fontSize: 14.5)),
                        Text(exTotal == 0 ? '' : '${localizeNumber(exDone, lang)}/${localizeNumber(exTotal, lang)}', style: const TextStyle(color: KColors.orange, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: exTotal == 0 ? 0 : exDone / exTotal,
                        minHeight: 8,
                        backgroundColor: KColors.orangeBorder,
                        color: KColors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                        exTotal == 0
                            ? (ar ? 'لا يوجد برنامج تمارين بعد' : 'No exercise programme yet')
                            : (ar ? 'تمارين اليوم: ${localizeNumber(exDone, lang)} من ${localizeNumber(exTotal, lang)}' : 'Today: $exDone of $exTotal done'),
                        style: const TextStyle(fontSize: 12.5, color: KColors.orangeTextSoft)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: KColors.cardBorder)),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                        child: const Icon(Icons.language_rounded, color: KColors.teal, size: 18),
                      ),
                      const SizedBox(width: 13),
                      Expanded(child: Text(t.language, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5))),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(color: KColors.hoverBg, borderRadius: BorderRadius.circular(11)),
                        child: Row(
                          children: [
                            _langChip(app, 'ع', 'ar'),
                            _langChip(app, 'EN', 'en'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                for (final r in rows) ...[
                  ListTile(
                    onTap: r.$4,
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(12)),
                      child: Icon(r.$1, color: KColors.teal, size: 18),
                    ),
                    title: Text(r.$2, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                    subtitle: Text(r.$3, style: const TextStyle(fontSize: 12, color: KColors.mutedFaint)),
                    trailing: r.$4 == null ? null : const Icon(Icons.chevron_right_rounded, color: KColors.dashedBorder),
                  ),
                  const Divider(height: 1),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: KColors.error, side: const BorderSide(color: Color(0xFFE8D3CF))),
            onPressed: () async {
              await app.logout();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.toastLoggedOut)));
              context.go('/welcome');
            },
            child: Text(t.logout),
          ),
          const SizedBox(height: 10),
          const Center(child: Text('Khutwa — v2.1.0', style: TextStyle(fontSize: 11.5, color: KColors.mutedFainter))),
        ],
      ),
    );
  }

  Widget _langChip(AppState app, String label, String code) {
    final active = app.lang == code;
    return GestureDetector(
      onTap: () => app.setLanguage(code),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: active ? KColors.teal : Colors.transparent, borderRadius: BorderRadius.circular(9)),
        child: Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: active ? Colors.white : KColors.muted)),
      ),
    );
  }
}
