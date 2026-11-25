import 'package:meta/meta.dart';

/// How long a cached value may be served, and when it should be refreshed.
///
/// * [ttl]: how long the value is kept at all. After this it is discarded and
///   never shown, not even when the network fails.
/// * [refreshAfter]: how long the value counts as fresh. While it is fresh
///   no network request is made. After it, the cached value is shown first
///   and refreshed in the background (stale-while-revalidate).
@immutable
final class CachePolicy {
  /// Always show the cache first (if any), then refresh in the background.
  const CachePolicy.staleWhileRevalidate({
    required this.ttl,
    this.refreshAfter = Duration.zero,
  }) : storesData = true;

  /// Serve from cache without touching the network until [ttl] runs out.
  const CachePolicy.cacheFirst({required this.ttl})
    : refreshAfter = ttl,
      storesData = true;

  /// Never read or write the cache.
  const CachePolicy.networkOnly()
    : ttl = Duration.zero,
      refreshAfter = Duration.zero,
      storesData = false;

  final Duration ttl;
  final Duration refreshAfter;
  final bool storesData;
}

/// Every cache policy used by the app, in one place.
///
/// Repositories refer to these by name; to change how fresh a piece of data
/// is, change it here.
abstract final class AppCachePolicies {
  static const categories = CachePolicy.cacheFirst(ttl: Duration(hours: 24));

  static const homeFeed = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 30),
    refreshAfter: Duration(minutes: 2),
  );

  static const restaurants = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 15),
    refreshAfter: Duration(minutes: 2),
  );

  static const reels = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 30),
    refreshAfter: Duration(minutes: 5),
  );

  static const restaurantMenu = CachePolicy.staleWhileRevalidate(
    ttl: Duration(hours: 6),
    refreshAfter: Duration(minutes: 1),
  );

  static const profile = CachePolicy.staleWhileRevalidate(
    ttl: Duration(hours: 24),
  );

  static const addresses = CachePolicy.staleWhileRevalidate(
    ttl: Duration(hours: 24),
  );

  static const favorites = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 15),
  );

  static const cart = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 5),
  );

  static const orders = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 5),
  );

  static const orderMessages = CachePolicy.staleWhileRevalidate(
    ttl: Duration(minutes: 5),
  );
}
