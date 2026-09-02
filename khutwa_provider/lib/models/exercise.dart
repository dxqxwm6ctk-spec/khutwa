/// An exercise/step within a live session protocol, or a home-plan item.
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
