/// One completed session in the therapist's earnings list: what the patient
/// paid them in cash, and the commission owed to Khutwa for it.
class EarningRecord {
  const EarningRecord({
    required this.patientName,
    required this.collected,
    required this.commission,
    required this.pct,
    required this.settled,
    this.waived = false,
    this.date,
  });

  final String patientName;

  /// Session fee + transport, collected in cash by the therapist.
  final int collected;
  final int commission;
  final int pct;

  /// Whether Khutwa has recorded the commission as received.
  final bool settled;

  /// Whether an admin let the therapist off this commission.
  final bool waived;
  final DateTime? date;

  int get net => collected - (waived ? 0 : commission);

  /// From `GET /api/earnings`: `{ amount, pct, status, createdAt,
  /// appointment: { scheduledAt, fee, transportFee, patient: { name } } }`.
  factory EarningRecord.fromJson(Map<String, dynamic> json) {
    final appt = json['appointment'] as Map<String, dynamic>? ?? const {};
    int n(Object? v) => (v as num?)?.toInt() ?? 0;
    return EarningRecord(
      patientName: ((appt['patient'] as Map<String, dynamic>?)?['name'] as String?)?.trim() ?? '',
      collected: n(appt['fee']) + n(appt['transportFee']) + n(json['lateFees']),
      commission: n(json['amount']),
      pct: n(json['pct']),
      settled: json['status'] == 'SETTLED',
      waived: json['status'] == 'WAIVED',
      date: DateTime.tryParse(appt['scheduledAt'] as String? ?? json['createdAt'] as String? ?? '')?.toLocal(),
    );
  }
}
