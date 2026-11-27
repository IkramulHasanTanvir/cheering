import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/food/data/codecs/food_codecs.dart';
import 'package:cheering/features/food/data/sources/food_remote_source.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/home_feed.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/reels_query.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';
import 'package:cheering/features/food/domain/repositories/food_repository.dart';
import 'package:cheering/shared/location/delivery_location.dart';
import 'package:cheering/features/food/data/codecs/food_query_params.dart';

final class RemoteFoodRepository implements FoodRepository {
  const RemoteFoodRepository(this._source, this._cache, this._location);

  final FoodRemoteSource _source;
  final CacheService _cache;
  final DeliveryLocation _location;

  @override
  Stream<HomeFeed> watchHomeFeed() {
    final at = _location.point;
    return _cache.watch(
      CacheKeys.homeFeed(lat: at?.latitude, lng: at?.longitude),
      policy: AppCachePolicies.homeFeed,
      codec: FoodCodecs.homeFeed,
      fetch: () => _source.homeFeed(at),
    );
  }

  @override
  Stream<List<FoodCategory>> watchCategories() => _cache.watch(
    CacheKeys.categories,
    policy: AppCachePolicies.categories,
    codec: FoodCodecs.category.list,
    fetch: _source.categories,
  );

  @override
  Stream<List<Restaurant>> watchRestaurants(RestaurantsQuery query) {
    final located = query.copyWith(
      lat: query.lat ?? _location.point?.latitude,
      lng: query.lng ?? _location.point?.longitude,
    );
    return _cache.watch(
      CacheKeys.restaurants(located.toMap()),
      policy: AppCachePolicies.restaurants,
      codec: FoodCodecs.restaurant.list,
      fetch: () => _source.restaurants(located),
    );
  }

  @override
  Stream<ReelsPage> watchReels(ReelsQuery query) {
    final located = query.copyWith(
      lat: query.lat ?? _location.point?.latitude,
      lng: query.lng ?? _location.point?.longitude,
    );
    return _cache.watch(
      CacheKeys.reels(located.toMap()),
      policy: AppCachePolicies.reels,
      codec: FoodCodecs.reelsPage,
      fetch: () => _source.reels(located),
    );
  }

  @override
  Future<Restaurant> restaurant(String id) async =>
      (await _source.restaurant(id, _location.point)).getOrThrow();

  @override
  Stream<List<MenuCategory>> watchMenu(String restaurantId) => _cache.watch(
    CacheKeys.restaurantMenu(restaurantId),
    policy: AppCachePolicies.restaurantMenu,
    codec: FoodCodecs.menuCategory.list,
    fetch: () => _source.menu(restaurantId),
  );
}
