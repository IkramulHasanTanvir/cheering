sealed class OrderTrackingEvent {
  const OrderTrackingEvent();
}

/// Start following [orderId]. Updates keep arriving while the screen is open
/// and the order is in progress.
final class OrderTrackingRequested extends OrderTrackingEvent {
  const OrderTrackingRequested(this.orderId);

  final String orderId;
}
