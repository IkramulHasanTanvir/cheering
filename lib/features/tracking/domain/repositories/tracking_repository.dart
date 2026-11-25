import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';

abstract interface class TrackingRepository {
  /// The current tracking, then fresh updates while the order is still in
  /// progress. Ends once the order is finished.
  Stream<OrderTracking> watchTracking(String orderId);
}
