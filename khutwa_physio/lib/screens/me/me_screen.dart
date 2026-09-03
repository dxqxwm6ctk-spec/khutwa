import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';

class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';

    final rows = [
      (Icons.place_outlined, t.myAddresses, ar ? '٣ عناوين محفوظة' : '3 saved addresses', () {}),
      (Icons.credit_card_outlined, t.paymentMethods, ar ? 'فيزا ••٤٤٢١ — CliQ' : 'Visa ••4421 — CliQ', () {}),
      (Icons.description_outlined, t.documents, ar ? 'ملفان مرفوعان' : '2 files uploaded', () {}),
      (Icons.family_restroom_outlined, t.family, ar ? 'الوالدة — تأهيل بعد كسر' : 'Mother — post-fracture rehab', () => context.push('/family')),
      (Icons.history_rounded, t.sessionHistory, ar ? '٤ حجوزات' : '4 bookings', () => context.go('/bookings')),
      (Icons.support_agent_rounded, t.helpSupport, ar ? 'واتساب — ٩٦٢٦٥٥٠٠١٢٣+' : 'WhatsApp — +962655001 23', () {}),
    ];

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
                  child: const Text('MA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Mohammad Al-Adwan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17)),
                      SizedBox(height: 3),
                      Text('+962795668123', style: TextStyle(color: Colors.white70, fontSize: 12.5)),
                    ],
                  ),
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
                        Text('3/8', style: const TextStyle(color: KColors.orange, fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: 0.375,
                        minHeight: 8,
                        backgroundColor: KColors.orangeBorder,
                        color: KColors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(ar ? 'تمارين اليوم: ٣ تمارين — ١٢ دقيقة' : "Today: 3 exercises — 12 minutes",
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
                    trailing: const Icon(Icons.chevron_right_rounded, color: KColors.dashedBorder),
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
