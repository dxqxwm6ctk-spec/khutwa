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
}
