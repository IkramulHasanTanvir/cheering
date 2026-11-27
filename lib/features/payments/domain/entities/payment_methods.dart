/// The `payment_method` values an order can carry.
abstract final class PaymentMethods {
  /// Cash on delivery, placed with `POST /orders`.
  static const String cash = 'COD';

  /// Paid online through EPS (bKash, Nagad, Rocket, cards), started with
  /// `POST /payments/eps`.
  static const String online = 'EPS';
}
