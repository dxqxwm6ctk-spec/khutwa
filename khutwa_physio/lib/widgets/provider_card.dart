import 'package:flutter/material.dart';

import '../models/bi.dart';
import '../models/provider.dart' as model;
import '../theme/colors.dart';
import 'star_rating.dart';

/// A therapist summary card used in search results and home lists.
class ProviderCard extends StatelessWidget {
  const ProviderCard({
    super.key,
    required this.provider,
    required this.lang,
    required this.onTap,
    this.distanceKm,
  });

  final model.Provider provider;
  final String lang;
  final VoidCallback onTap;

  /// Distance from the patient, when known.
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final isAr = lang == 'ar';
    final kmValue = distanceKm?.toStringAsFixed(1);
    final km = kmValue == null ? null : (isAr ? arabicDigits(kmValue) : kmValue);
    final price = localizeNumber(provider.price, lang);
    final rating = isAr ? arabicDigits(provider.rating.toStringAsFixed(1)) : provider.rating.toStringAsFixed(1);
    final reviews = localizeNumber(provider.reviewCount, lang);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: KColors.cardBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: KColors.tealTint,
                child: Text(
                  provider.initials.pick(lang),
                  style: const TextStyle(
                    color: KColors.teal,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      provider.name.pick(lang),
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: KColors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      provider.spec.pick(lang),
                      style: const TextStyle(fontSize: 12.5, color: KColors.muted),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StarRating(rating: provider.rating),
                        const SizedBox(width: 4),
                        Text('$rating ($reviews)', style: const TextStyle(fontSize: 12, color: KColors.muted)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 13, color: KColors.mutedFaint),
                        const SizedBox(width: 2),
                        Text(km == null ? provider.area.pick(lang) : '${provider.area.pick(lang)} · $km ${lang == 'ar' ? 'كم' : 'km'}',
                            style: const TextStyle(fontSize: 11.5, color: KColors.mutedFaint)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$price ${lang == 'ar' ? 'د.أ' : 'JOD'}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: KColors.teal, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  if (provider.next.pick(lang).isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: KColors.tealTint,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      provider.next.pick(lang),
                      style: const TextStyle(fontSize: 10.5, color: KColors.teal, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
