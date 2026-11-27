import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/favorites/data/sources/favorites_remote_source.dart';
import 'package:cheering/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:cheering/features/food/food_data.dart';

final class RemoteFavoritesRepository implements FavoritesRepository {
  const RemoteFavoritesRepository(this._source, this._cache);

  final FavoritesRemoteSource _source;
  final CacheService _cache;

  @override
  Stream<List<Restaurant>> watchFavorites() => _cache.watch(
    CacheKeys.favorites,
    policy: AppCachePolicies.favorites,
    codec: FoodCodecs.restaurant.list,
    fetch: _source.getFavorites,
  );

  @override
  Future<bool> toggle(String restaurantId) async {
    final isFavorite = (await _source.toggle(restaurantId)).getOrThrow();
    // The server returns only the flag, not the list, so the cached list is
    // dropped and refetched on the next watch.
    await _cache.evict(CacheKeys.favorites);
    return isFavorite;
  }
}
