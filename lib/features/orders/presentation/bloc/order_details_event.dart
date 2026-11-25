sealed class OrderDetailsEvent {
  const OrderDetailsEvent();
}

final class OrderDetailsRequested extends OrderDetailsEvent {
  const OrderDetailsRequested(this.orderId);

  final String orderId;
}

/// The customer confirmed cancelling. Repeated taps are ignored.
final class OrderCancelled extends OrderDetailsEvent {
  const OrderCancelled({required this.orderId, required this.reason});

  final String orderId;
  final String reason;
}
