import 'bi.dart';

class Address {
  const Address({required this.id, required this.title, required this.detail});

  final String id;
  final Bi title;
  final Bi detail;

  /// From `GET/POST /api/patients/addresses`:
  /// `{ id, titleAr, titleEn, detailAr, detailEn, lat, lng, isDefault }`.
  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        title: Bi(json['titleAr'] as String? ?? '', json['titleEn'] as String? ?? ''),
        detail: Bi(json['detailAr'] as String? ?? '', json['detailEn'] as String? ?? ''),
      );
}
