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
}
