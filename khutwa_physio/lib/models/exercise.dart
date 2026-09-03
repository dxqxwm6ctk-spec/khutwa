import 'bi.dart';

class Exercise {
  const Exercise({required this.id, required this.title, required this.meta});

  final String id;
  final Bi title;
  final Bi meta;

  /// From `GET /api/exercises`: `{ id, titleAr, titleEn, metaAr, metaEn, kind }`.
  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String? ?? '',
        title: Bi(json['titleAr'] as String? ?? '', json['titleEn'] as String? ?? ''),
        meta: Bi(json['metaAr'] as String? ?? '', json['metaEn'] as String? ?? ''),
      );
}
