import 'bi.dart';

class PaymentMethod {
  const PaymentMethod({
    required this.id,
    required this.title,
    required this.meta,
    this.mostUsed = false,
    this.available = true,
  });

  final String id; // cash, card, cliq, wallet
  final Bi title;
  final Bi meta;
  final bool mostUsed;

  /// False for methods shown but not yet processed by the backend.
  final bool available;
}
