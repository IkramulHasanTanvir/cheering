import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/food/food_data.dart';

final class FavoritesRemoteSource {
  const FavoritesRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<List<Restaurant>>> getFavorites() => _client.get(
    ApiEndpoints.favorites,
    fromJson: (json) =>
        FoodCodecs.restaurant.list.decode(json as Map<String, dynamic>),
  );

  /// Returns whether the restaurant is a favorite after the toggle.
  Future<ApiResult<bool>> toggle(String restaurantId) => _client.post(
    ApiEndpoints.toggleFavorite(restaurantId),
    fromJson: (json) {
      final data = (json as Map<String, dynamic>)['data'];
      return data is Map<String, dynamic> && data['is_favorite'] == true;
    },
  );
}
