import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';

abstract interface class OrdersRepository {
  /// Places an order for the current cart.
  Future<OrderDetail> place(NewOrder order);

  /// Cached orders first, then the server's when they changed.
  Stream<List<Order>> watchOrders(OrdersQuery query);

  Future<OrderDetail> details(String orderId);

  Future<void> cancel(String orderId, String reason);

  Future<void> review(OrderReview review);
}
