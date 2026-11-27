import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/orders/data/codecs/order_codecs.dart';
import 'package:cheering/features/orders/data/sources/orders_remote_source.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';
import 'package:cheering/features/orders/domain/repositories/orders_repository.dart';
import 'package:cheering/features/orders/data/codecs/orders_query_params.dart';

final class RemoteOrdersRepository implements OrdersRepository {
  const RemoteOrdersRepository(this._source, this._cache);

  final OrdersRemoteSource _source;
  final CacheService _cache;

  @override
  Future<OrderDetail> place(NewOrder order) async {
    final placed = (await _source.place(order)).getOrThrow();
    // The server emptied the cart; the next cart read must not show it.
    await _cache.evict(CacheKeys.cart);
    return placed;
  }

  @override
  Stream<List<Order>> watchOrders(OrdersQuery query) => _cache.watch(
    CacheKeys.orders(query.toMap()),
    policy: AppCachePolicies.orders,
    codec: OrderCodecs.list,
    fetch: () => _source.list(query),
  );

  @override
  Future<OrderDetail> details(String orderId) async =>
      (await _source.details(orderId)).getOrThrow();

  @override
  Future<void> cancel(String orderId, String reason) async =>
      (await _source.cancel(orderId, reason)).getOrThrow();

  @override
  Future<void> review(OrderReview review) async =>
      (await _source.review(review)).getOrThrow();
}
