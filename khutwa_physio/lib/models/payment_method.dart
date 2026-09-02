import 'bi.dart';

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.title,
    required this.meta,
    this.mostUsed = false,
  });

  final String id; // cash, card, cliq, wallet
  final Bi title;
  final Bi meta;
  final bool mostUsed;
}
