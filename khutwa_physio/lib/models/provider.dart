import 'bi.dart';

/// A physiotherapy provider (physio/therapist).
class Provider {
  const Provider({
    required this.id,
    required this.category,
    required this.gender,
    required this.rating,
    required this.reviewCount,
    required this.price,
    required this.distanceKm,
    required this.experienceYears,
    required this.sessionsCount,
    required this.initials,
    required this.name,
    required this.spec,
    required this.area,
    required this.next,
    required this.bio,
    required this.tags,
  });

  final int id;
  final String category; // sports, postop, neuro, back, peds
  final String gender; // f, m
  final double rating;
  final int reviewCount;
  final int price; // JOD
  final double distanceKm;
  final int experienceYears;
  final int sessionsCount;
  final Bi initials;
  final Bi name;
  final Bi spec;
  final Bi area;
  final Bi next;
  final Bi bio;
  final List<Bi> tags;
}
