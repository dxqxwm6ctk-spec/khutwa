/// A single payout/payment line item in the provider (therapist) earnings
/// history.
class PaymentRecord {
  final String nameAr;
  final String nameEn;
  final bool isCash;
  final int amount;
  final bool settled;
  final String whenAr;
  final String whenEn;

  const PaymentRecord({
    required this.nameAr,
    required this.nameEn,
    required this.isCash,
    required this.amount,
    required this.settled,
    required this.whenAr,
    required this.whenEn,
  });

  /// From `GET /api/payouts`: `{ id, amount, status, createdAt, appointmentId }`.
  /// The backend Payout has no patient name or cash/app method attached
  /// directly — those live on the linked Appointment, which this endpoint
  /// doesn't include. [nameAr]/[nameEn] fall back to a generic label and
  /// [isCash] defaults to true; see gap noted in the wiring report.
  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.tryParse(json['createdAt'] as String? ?? '');
    final when = createdAt == null
        ? ''
        : '${createdAt.day}/${createdAt.month} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
    return PaymentRecord(
      nameAr: 'جلسة',
      nameEn: 'Session',
      isCash: true,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      settled: (json['status'] as String?) == 'SETTLED',
      whenAr: when,
      whenEn: when,
    );
  }
}
