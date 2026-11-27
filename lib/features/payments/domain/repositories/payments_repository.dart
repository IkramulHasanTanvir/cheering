import 'package:cheering/features/payments/domain/entities/online_payment.dart';

abstract interface class PaymentsRepository {
  /// Starts an EPS payment for the current cart and remembers its id until
  /// it settles. Fails like placing an order would (closed store, bad
  /// promo, ...). Nothing is ordered yet.
  Future<OnlinePayment> startEps(NewOnlinePayment request);

  /// The payment as the server sees it now.
  Future<OnlinePayment> status(String paymentId);

  /// Asks for the payment's status until it settles or the wait runs out,
  /// emitting every answer. The last one is still
  /// [PaymentStatus.initiated] when EPS has not confirmed in time; the
  /// server keeps checking and creates the order later.
  Stream<OnlinePayment> confirm(String paymentId);

  /// A payment started on this device that never settled, e.g. because the
  /// app was closed on EPS's page.
  Future<String?> pendingPaymentId();

  /// Stops tracking the pending payment.
  Future<void> forgetPendingPayment();
}
