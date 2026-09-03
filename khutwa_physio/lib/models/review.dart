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
        (name.isEmpty ? '?' : name.substring(0, 1));
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final when = createdAt == null ? '' : _relativeTime(createdAt);
    return Review(
      initials: initials,
      name: Bi(name, name),
      stars: (json['stars'] as num?)?.toInt() ?? 5,
      when: Bi(when, when),
      text: Bi(json['textAr'] as String? ?? '', json['textEn'] as String? ?? ''),
    );
  }

  static String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'now';
  }
}
