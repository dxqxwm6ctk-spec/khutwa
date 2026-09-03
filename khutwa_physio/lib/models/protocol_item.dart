/// An exercise/step within a live session protocol, or a home-plan item
/// (provider side). Named ProtocolItem (rather than reusing the patient
/// app's Exercise model) since its shape (Ar/En pairs) differs from
/// Exercise's Bi-based fields.
class ProtocolItem {
  final String titleAr;
  final String titleEn;
  final String metaAr;
  final String metaEn;

  const ProtocolItem({
    required this.titleAr,
    required this.titleEn,
    required this.metaAr,
    required this.metaEn,
  });
}
