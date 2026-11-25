import 'package:cheering/core/cache/cache_key.dart';

/// Every cache key used by the app, in one place.
abstract final class CacheKeys {
  static const profile = CacheKey('profile');
  static const addresses = CacheKey('addresses');
  static const categories = CacheKey('categories');
  static const cart = CacheKey('cart');
  static const favorites = CacheKey('favorites');

  /// Coordinates are rounded to ~100 m so tiny GPS jitter reuses the cache,
  /// while a different delivery area gets its own feed.
  static CacheKey homeFeed({double? lat, double? lng}) => CacheKey(
    'home_feed',
    {'lat': lat?.toStringAsFixed(3), 'lng': lng?.toStringAsFixed(3)},
  );

  static CacheKey restaurants(Map<String, Object?> query) =>
      CacheKey('restaurants', query);

  static CacheKey reels(Map<String, Object?> query) => CacheKey('reels', query);

  static CacheKey orders(Map<String, Object?> query) =>
      CacheKey('orders', query);

  static CacheKey restaurantMenu(String restaurantId) =>
      CacheKey('restaurant_menu', {'restaurant': restaurantId});

  static CacheKey orderMessages(String orderId) =>
      CacheKey('order_messages', {'order': orderId});
}
