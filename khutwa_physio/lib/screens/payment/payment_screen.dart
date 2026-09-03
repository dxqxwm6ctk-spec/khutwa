import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../data/mock_data.dart';
import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/sticky_bottom_bar.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final promoController = TextEditingController();

  @override
  void dispose() {
    promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final ar = lang == 'ar';
    final p = app.selectedProviderDetail;
    final unit = ar ? 'د.أ' : 'JOD';

    if (p == null) {
      return Scaffold(
        appBar: AppBar(title: Text(t.paymentMethod)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.paymentMethod)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: KColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 23,
                            backgroundColor: KColors.tealTint,
                            child: Text(p.initials.pick(lang), style: const TextStyle(color: KColors.teal, fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(p.name.pick(lang), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                        ],
                      ),
                      const Divider(height: 28),
                      _priceLine(t.sessionFee, '${localizeNumber(app.bookingBasePrice, lang)} $unit'),
                      const SizedBox(height: 8),
                      _priceLine(t.transportFee, '${localizeNumber(AppState.transportFee, lang)} $unit'),
                      if (app.promoApplied) ...[
                        const SizedBox(height: 8),
                        _priceLine(t.discount, '-${localizeNumber(AppState.promoDiscount, lang)} $unit', color: KColors.success, bold: true),
                      ],
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(t.total, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('${localizeNumber(app.bookingTotal, lang)} $unit',
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 20, color: KColors.teal)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(t.paymentMethod, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                for (final m in MockData.paymentMethods) ...[
                  _PayOption(
                    title: m.title.pick(lang),
                    meta: m.meta.pick(lang),
                    mostUsedLabel: m.mostUsed ? (ar ? 'الأكثر استخداماً' : 'Most used') : null,
                    selected: app.bookingPaymentId == m.id,
                    onTap: () => app.setPaymentMethod(m.id),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: promoController,
                        decoration: InputDecoration(hintText: t.promoCode),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: KColors.ink, minimumSize: const Size(0, 50)),
                      onPressed: () {
                        if (promoController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(ar ? 'أدخل كود الخصم' : 'Enter a promo code')),
                          );
                          return;
                        }
                        app.applyPromo();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.promoApplied)));
                      },
                      child: Text(t.applyPromo),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: KColors.tealTint, borderRadius: BorderRadius.circular(18)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 17, color: KColors.teal),
                      const SizedBox(width: 10),
                      Expanded(child: Text(t.policyNote, style: const TextStyle(fontSize: 12.5, color: Color(0xFF3D5B56), height: 1.7))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          StickyBottomBar(
            child: ElevatedButton(
              onPressed: app.bookingSubmitting
                  ? null
                  : () async {
                      final ok = await app.confirmBooking();
                      if (!context.mounted) return;
                      if (ok) {
                        context.push('/confirm');
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(app.bookingError ?? (ar ? 'حدث خطأ' : 'Something went wrong'))),
                        );
                      }
                    },
              child: app.bookingSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(t.confirmAndPay),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceLine(String label, String value, {Color color = KColors.bodyText, bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13.5, color: color)),
        Text(value, style: TextStyle(fontSize: 13.5, color: color, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      ],
    );
  }
}

class _PayOption extends StatelessWidget {
  const _PayOption({
    required this.title,
    required this.meta,
    required this.selected,
    required this.onTap,
    this.mostUsedLabel,
  });

  final String title;
  final String meta;
  final bool selected;
  final VoidCallback onTap;
  final String? mostUsedLabel;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? KColors.tealTint : Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: selected ? KColors.teal : KColors.cardBorder, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
              color: selected ? KColors.teal : KColors.dashedBorder,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                  Text(meta, style: const TextStyle(fontSize: 12.5, color: KColors.muted)),
                ],
              ),
            ),
            if (mostUsedLabel != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: KColors.bg, borderRadius: BorderRadius.circular(8)),
                child: Text(mostUsedLabel!, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: KColors.muted)),
              ),
          ],
        ),
      ),
    );
  }
}
