import 'bi.dart';

class Address {
  const Address({
    required this.id,
    required this.title,
    required this.detail,
    this.lat,
    this.lng,
    this.isDefault = false,
  });

  final String id;
  final Bi title;
  final Bi detail;
  final double? lat;
  final double? lng;
  final bool isDefault;

  /// From `GET/POST /api/patients/addresses`:
  /// `{ id, titleAr, titleEn, detailAr, detailEn, lat, lng, isDefault }`.
  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        title: Bi(json['titleAr'] as String? ?? '', json['titleEn'] as String? ?? ''),
        detail: Bi(json['detailAr'] as String? ?? '', json['detailEn'] as String? ?? ''),
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
        isDefault: json['isDefault'] as bool? ?? false,
      );
}
