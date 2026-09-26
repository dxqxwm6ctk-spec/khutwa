import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart' as pv;

import '../../l10n/app_localizations.dart';
import '../../models/bi.dart';
import '../../models/review.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../widgets/star_rating.dart';

class PhysioScreen extends StatefulWidget {
  const PhysioScreen({super.key, required this.providerId});

  final String providerId;

  @override
  State<PhysioScreen> createState() => _PhysioScreenState();
}

class _PhysioScreenState extends State<PhysioScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = pv.Provider.of<AppState>(context, listen: false);
      app.selectProvider(widget.providerId);
      app.loadSelectedProvider();
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final app = pv.Provider.of<AppState>(context);
    final lang = app.lang;
    final providerId = widget.providerId;
    final p = app.selectedProviderDetail;
    final bookmarked = app.isBookmarked(providerId);

    if (p == null) {
      return Scaffold(
        body: Center(
          child: app.selectedProviderLoading
              ? const CircularProgressIndicator()
              : Text(lang == 'ar' ? 'تعذّر تحميل الملف' : 'Could not load profile'),
        ),
      );
    }

    final reviews = app.selectedProviderReviews.cast<Review>();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [KColors.teal, KColors.tealDark]),
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _roundIconButton(Icons.arrow_back_rounded, () => context.pop()),
                            _roundIconButton(
                              bookmarked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                              () => app.toggleBookmark(providerId),
                              color: bookmarked ? KColors.orange : Colors.white,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: Colors.white.withValues(alpha: 0.16),
                              child: Text(p.initials.pick(lang),
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.name.pick(lang),
                                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 4),
                                  Text(p.spec.pick(lang),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13.5)),
                                  const SizedBox(height: 8),
                                  Text(p.area.pick(lang),
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            _statTile(localizeNumber(p.rating, lang), lang == 'ar' ? 'التقييم' : 'Rating'),
                            _statTile(localizeNumber(p.experienceYears, lang), lang == 'ar' ? 'خبرة' : 'Experience'),
                            _statTile(localizeNumber(p.sessionsCount, lang), lang == 'ar' ? 'جلسة منزلية' : 'Home sessions'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.about, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 9),
                      Text(p.bio.pick(lang), style: const TextStyle(fontSize: 14, color: KColors.bodyText, height: 1.85)),
                      if (p.tags.isNotEmpty) ...[
                      const SizedBox(height: 22),
                      Text(t.conditionsTreated, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 11),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: p.tags
                            .map((tag) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(99),
                                    border: Border.all(color: KColors.cardBorder),
                                  ),
                                  child: Text(tag.pick(lang), style: const TextStyle(fontSize: 13, color: KColors.bodyText)),
                                ))
                            .toList(),
                      ),
                      ],
                      const SizedBox(height: 22),
                      Text(t.reviews, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 11),
                      for (final r in reviews) ...[
                        Container(
                          padding: const EdgeInsets.all(15),
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: KColors.cardBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 17,
                                    backgroundColor: KColors.orangeTint,
                                    child: Text(r.initials, style: const TextStyle(fontSize: 11.5, color: KColors.orange, fontWeight: FontWeight.w700)),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text(r.name.pick(lang), style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))),
                                  StarRating(rating: r.stars.toDouble()),
                                ],
                              ),
                              const SizedBox(height: 9),
                              Text(r.text.pick(lang), style: const TextStyle(fontSize: 13.5, color: KColors.bodyText, height: 1.75)),
                              const SizedBox(height: 6),
                              Text(r.when.pick(lang), style: const TextStyle(fontSize: 11.5, color: KColors.mutedFainter)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.of(context).padding.bottom),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: KColors.cardBorder))),
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${localizeNumber(p.price, lang)} ${lang == "ar" ? "د.أ" : "JOD"}',
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: KColors.teal)),
                    Text(lang == 'ar' ? 'للجلسة المنزلية' : 'per home session', style: const TextStyle(fontSize: 11.5, color: KColors.mutedFaint)),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      app.selectProvider(providerId);
                      app.resetBookingDraft();
                      context.push('/booking');
                    },
                    child: Text(t.bookSession),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton(IconData icon, VoidCallback onTap, {Color color = Colors.white}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        borderRadius: BorderRadius.circular(13),
        onTap: onTap,
        child: SizedBox(width: 40, height: 40, child: Icon(icon, color: color, size: 19)),
      ),
    );
  }

  Widget _statTile(String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
            Text(label, style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.62))),
          ],
        ),
      ),
    );
  }
}
