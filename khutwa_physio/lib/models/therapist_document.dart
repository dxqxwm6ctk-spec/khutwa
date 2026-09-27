/// A verification paper the therapist uploaded (metadata only).
class TherapistDocument {
  const TherapistDocument({required this.id, required this.kind, required this.name, required this.mimeType, required this.sizeBytes});

  final String id;

  /// LICENSE, ID, DEGREE, CLEARANCE or OTHER.
  final String kind;
  final String name;
  final String mimeType;
  final int sizeBytes;

  bool get isImage => mimeType.startsWith('image/');

  factory TherapistDocument.fromJson(Map<String, dynamic> json) => TherapistDocument(
        id: json['id'] as String? ?? '',
        kind: json['kind'] as String? ?? 'OTHER',
        name: json['name'] as String? ?? '',
        mimeType: json['mimeType'] as String? ?? '',
        sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      );
}
