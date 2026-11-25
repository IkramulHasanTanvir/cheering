import 'package:cheering/features/orders/domain/entities/order_requests.dart';

sealed class OrderListEvent {
  const OrderListEvent();
}

/// Load (or refresh) the list for [query], e.g. a status tab.
final class OrdersRequested extends OrderListEvent {
  const OrdersRequested([this.query = const OrdersQuery()]);

  final OrdersQuery query;
}
