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

  /// From `GET /api/payouts`: `{ id, amount, status, createdAt,
  /// appointment: { scheduledAt, paymentCollection, patient: { name } } }`.
  factory PaymentRecord.fromJson(Map<String, dynamic> json) {
    final appointment = json['appointment'] as Map<String, dynamic>?;
    final patientName = ((appointment?['patient'] as Map<String, dynamic>?)?['name'] as String?)?.trim() ?? '';
    final at = DateTime.tryParse(
      appointment?['scheduledAt'] as String? ?? json['createdAt'] as String? ?? '',
    )?.toLocal();
    final when = at == null
        ? ''
        : '${at.day}/${at.month} ${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    return PaymentRecord(
      nameAr: patientName.isEmpty ? 'جلسة' : patientName,
      nameEn: patientName.isEmpty ? 'Session' : patientName,
      isCash: appointment?['paymentCollection'] != 'APP',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      settled: (json['status'] as String?) == 'SETTLED',
      whenAr: when,
      whenEn: when,
    );
  }
}
