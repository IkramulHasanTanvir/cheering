import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/home_feed.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/reel.dart';
import 'package:cheering/features/food/domain/entities/reels_query.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

/// Restaurants, menus and the home feed.
///
/// Requests are made for the user's delivery location (distance, fees and
/// availability depend on it) unless a query sets its own coordinates.
abstract interface class FoodRepository {
  Stream<HomeFeed> watchHomeFeed();

  Stream<List<FoodCategory>> watchCategories();

  Stream<List<Restaurant>> watchRestaurants(RestaurantsQuery query);

  Stream<ReelsPage> watchReels(ReelsQuery query);

  Future<Restaurant> restaurant(String id);

  /// Cached menu first, then the server's when it changed. Opening an item
  /// after its restaurant reuses the cached menu.
  Stream<List<MenuCategory>> watchMenu(String restaurantId);
}
