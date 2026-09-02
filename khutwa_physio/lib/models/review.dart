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
}
