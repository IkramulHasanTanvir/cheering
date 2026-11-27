import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/food/data/codecs/food_codecs.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/home_feed.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/reels_query.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';
import 'package:cheering/shared/location/delivery_location.dart';
import 'package:cheering/features/food/data/codecs/food_query_params.dart';

final class FoodRemoteSource {
  const FoodRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<HomeFeed>> homeFeed(GeoPoint? at) => _client.get(
    ApiEndpoints.homeFeed,
    queryParameters: _location(at),
    fromJson: (json) => FoodCodecs.homeFeed.decode(_data(json)),
  );

  Future<ApiResult<List<Restaurant>>> restaurants(RestaurantsQuery query) =>
      _client.get(
        ApiEndpoints.restaurants,
        queryParameters: query.toMap(),
        fromJson: (json) => _list(json, FoodCodecs.restaurant.decode),
      );

  Future<ApiResult<Restaurant>> restaurant(String id, GeoPoint? at) =>
      _client.get(
        ApiEndpoints.restaurantDetails(id),
        queryParameters: _location(at),
        fromJson: (json) => FoodCodecs.restaurant.decode(_data(json)),
      );

  Future<ApiResult<List<MenuCategory>>> menu(String restaurantId) =>
      _client.get(
        ApiEndpoints.restaurantMenu(restaurantId),
        requiresAuth: false,
        fromJson: (json) => _list(json, FoodCodecs.menuCategory.decode),
      );

  Future<ApiResult<List<FoodCategory>>> categories() => _client.get(
    ApiEndpoints.categories,
    requiresAuth: false,
    fromJson: (json) => _list(json, FoodCodecs.category.decode),
  );

  Future<ApiResult<ReelsPage>> reels(ReelsQuery query) => _client.get(
    ApiEndpoints.reels,
    queryParameters: query.toMap(),
    requiresAuth: false,
    fromJson: (json) =>
        FoodCodecs.reelsPage.decode(json as Map<String, dynamic>),
  );

  static Map<String, dynamic>? _location(GeoPoint? at) =>
      at == null ? null : {'lat': at.latitude, 'lng': at.longitude};

  static Map<String, dynamic> _data(dynamic json) =>
      (json as Map<String, dynamic>).object('data') ?? const {};

  static List<T> _list<T>(
    dynamic json,
    T Function(Map<String, dynamic>) decode,
  ) => (json as Map<String, dynamic>).list('data', decode);
}
