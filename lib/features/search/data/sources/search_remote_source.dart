import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/food/food_data.dart';
import 'package:cheering/features/search/domain/entities/search_filters.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';
import 'package:cheering/shared/location/delivery_location.dart';

final class SearchRemoteSource {
  const SearchRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<SearchResult>> search(
    String query, {
    required SearchSort sort,
    GeoPoint? at,
    int limit = 20,
  }) => _client.get(
    ApiEndpoints.search,
    requiresAuth: false,
    queryParameters: {
      'q': query,
      'limit': limit,
      'offset': 0,
      'lat': ?at?.latitude,
      'lng': ?at?.longitude,
      'sort': ?_sortParam(sort),
    },
    fromJson: (json) {
      final data = (json as Map<String, dynamic>).object('data') ?? const {};
      return SearchResult(
        restaurants: data.list('restaurants', FoodCodecs.restaurant.decode),
        items: data.list('items', FoodCodecs.menuItem.decode),
        categories: data.list('categories', FoodCodecs.category.decode),
      );
    },
  );

  static String? _sortParam(SearchSort sort) => switch (sort) {
    SearchSort.rating => '-rating_avg',
    SearchSort.deliveryTime => 'prep_time',
    SearchSort.priceLowToHigh => 'price',
    SearchSort.relevance => null,
  };
}
