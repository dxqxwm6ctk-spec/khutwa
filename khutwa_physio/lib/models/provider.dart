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
    this.lat,
    this.lng,
  });

  /// Approximate (~1 km) base location, when the therapist has one.
  final double? lat;
  final double? lng;

  /// Backend therapist id (TherapistProfile.userId, a cuid). Mock data used a
  /// small int here; the live API uses the user's string id.
  final String id;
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

  /// Builds a [Provider] from `GET /api/therapists` (list) or
  /// `GET /api/therapists/:id` (detail) response shape:
  /// `{ userId, category, gender, bioAr, bioEn, specialtyAr, specialtyEn,
  ///    price, experienceYears, areaAr, areaEn, rating, ratingCount,
  ///    sessionsCount, user: { id, name, phone, avatarInitials } }`.
  /// The backend has no per-provider "distance" or "next available slot"
  /// concept yet, so [distanceKm] defaults to 0 and [next] to an empty
  /// bilingual string — screens showing them will just show "0 km"/blank
  /// until a real endpoint exists.
  factory Provider.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    final name = (user?['name'] as String?)?.trim() ?? '';
    final initials = _initialsFrom(name);
    final genderRaw = (json['gender'] as String?)?.toUpperCase();
    return Provider(
      id: json['userId'] as String? ?? user?['id'] as String? ?? '',
      category: json['category'] as String? ?? '',
      gender: genderRaw == 'FEMALE' ? 'f' : 'm',
      rating: (json['rating'] as num?)?.toDouble() ?? 5.0,
      reviewCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      price: (json['price'] as num?)?.toInt() ?? 0,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0.0,
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      sessionsCount: (json['sessionsCount'] as num?)?.toInt() ?? 0,
      initials: Bi(initials, initials),
      name: Bi(name, name),
      spec: Bi(json['specialtyAr'] as String? ?? '', json['specialtyEn'] as String? ?? ''),
      area: Bi(json['areaAr'] as String? ?? '', json['areaEn'] as String? ?? ''),
      next: _nextLabel(DateTime.tryParse(json['nextAvailable'] as String? ?? '')?.toLocal()),
      bio: Bi(json['bioAr'] as String? ?? '', json['bioEn'] as String? ?? ''),
      tags: const [],
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
    );
  }

  /// "Today 4:00 PM" / "Tomorrow 9:00 AM" / "Thu 10:30 AM"; empty when the
  /// API didn't compute it or the therapist is fully booked.
  static Bi _nextLabel(DateTime? at) {
    if (at == null) return const Bi('', '');
    final now = DateTime.now();
    final days = DateTime(at.year, at.month, at.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    const dowAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
    const dowEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final h12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final hm = '$h12:${at.minute.toString().padLeft(2, '0')}';
    final ar = '${days == 0 ? 'اليوم' : days == 1 ? 'غداً' : dowAr[at.weekday - 1]} ${arabicDigits(hm)} ${at.hour < 12 ? 'ص' : 'م'}';
    final en = '${days == 0 ? 'Today' : days == 1 ? 'Tomorrow' : dowEn[at.weekday - 1]} $hm ${at.hour < 12 ? 'AM' : 'PM'}';
    return Bi(ar, en);
  }

  static String _initialsFrom(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1);
    return parts.first.substring(0, 1) + parts.last.substring(0, 1);
  }
}
