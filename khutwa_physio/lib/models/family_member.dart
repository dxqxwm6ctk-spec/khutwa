import 'bi.dart';

class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.initials,
    required this.name,
    required this.relation,
    required this.age,
    required this.hasActivePlan,
  });

  final String id;
  final String initials;
  final Bi name;
  final Bi relation;
  final int age;
  final bool hasActivePlan;

  /// From `GET/POST /api/patients/family`:
  /// `{ id, nameAr, nameEn, relationAr, relationEn, age, initials }`.
  /// The backend has no per-family-member "active plan" concept yet, so
  /// [hasActivePlan] defaults to false — see gap noted in the wiring report.
  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
        id: json['id'] as String,
        initials: json['initials'] as String? ?? '',
        name: Bi(json['nameAr'] as String? ?? '', json['nameEn'] as String? ?? ''),
        relation: Bi(json['relationAr'] as String? ?? '', json['relationEn'] as String? ?? ''),
        age: (json['age'] as num?)?.toInt() ?? 0,
        hasActivePlan: false,
      );
}
