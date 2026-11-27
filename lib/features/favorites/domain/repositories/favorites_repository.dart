import 'package:cheering/features/food/food_domain.dart';

/// The signed-in user's favorite restaurants.
abstract interface class FavoritesRepository {
  /// Cached favorites first, then fresh data when it changed.
  Stream<List<Restaurant>> watchFavorites();

  /// Flips the favorite flag on the server and returns the new value.
  Future<bool> toggle(String restaurantId);
}
