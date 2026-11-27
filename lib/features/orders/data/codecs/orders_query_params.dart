import 'package:cheering/features/orders/domain/entities/order_requests.dart';

/// Query parameters (and cache key input) for the order list request.
extension OrdersQueryParams on OrdersQuery {
  Map<String, Object?> toMap() => {
    'limit': limit,
    'offset': offset,
    if (statusFilter case final s? when s.isNotEmpty) 'status_filter': s,
    if (sort case final s? when s.isNotEmpty) 'sort': s,
  };
}
