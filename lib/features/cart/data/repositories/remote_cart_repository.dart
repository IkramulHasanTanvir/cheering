import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/cart/data/codecs/cart_codecs.dart';
import 'package:cheering/features/cart/data/sources/cart_remote_source.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';

final class RemoteCartRepository implements CartRepository {
  const RemoteCartRepository(this._source, this._cache);

  final CartRemoteSource _source;
  final CacheService _cache;

  @override
  Stream<Cart> watchCart() => _cache.watch(
    CacheKeys.cart,
    policy: AppCachePolicies.cart,
    codec: CartCodecs.cart,
    fetch: _source.getCart,
  );

  @override
  Future<Cart> addItem(AddCartItem item) async =>
      _saved((await _source.addItem(item)).getOrThrow());

  @override
  Future<Cart> setItemQuantity(
    String lineId,
    int quantity, {
    String? notes,
  }) async {
    if (quantity <= 0) return removeItem(lineId);
    return _saved(
      (await _source.setItemQuantity(
        lineId,
        quantity,
        notes: notes,
      )).getOrThrow(),
    );
  }

  @override
  Future<Cart> removeItem(String lineId) async {
    final cart =
        (await _source.removeItem(lineId)).getOrThrow() ??
        (await _source.getCart()).getOrThrow();
    return _saved(cart);
  }

  @override
  Future<CheckoutSummary> checkoutSummary(CheckoutQuery query) async =>
      (await _source.checkoutSummary(query)).getOrThrow();

  /// Writes the server's cart through to the cache so the next read is instant.
  Future<Cart> _saved(Cart cart) async {
    await _cache.put(
      CacheKeys.cart,
      cart,
      policy: AppCachePolicies.cart,
      codec: CartCodecs.cart,
    );
    return cart;
  }
}
