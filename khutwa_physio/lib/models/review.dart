import '../core/format.dart';
import 'bi.dart';

class Review {
  const Review({
    required this.initials,
    required this.name,
    required this.stars,
    required this.when,
    required this.text,
  });

  final String initials;
  final Bi name;
  final int stars;
  final Bi when;
  final Bi text;

  /// From a therapist detail response's `reviews[]`:
  /// `{ stars, textAr, textEn, createdAt, author: { name, avatarInitials } }`.
  factory Review.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>?;
    final name = (author?['name'] as String?)?.trim() ?? '';
    final initials = author?['avatarInitials'] as String? ??
        initialsOf(name);
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal();
    return Review(
      initials: initials,
      name: Bi(name, name),
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      when: createdAt == null ? const Bi('', '') : Bi(dayMonth(createdAt, true), dayMonth(createdAt, false)),
      text: Bi(json['textAr'] as String? ?? '', json['textEn'] as String? ?? ''),
    );
  }
}
