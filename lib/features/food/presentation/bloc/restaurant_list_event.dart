import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

/// Every event changes which restaurants are shown; only the latest load is
/// kept, so a slow response can never replace a newer filter's results.
sealed class RestaurantListEvent {
  const RestaurantListEvent();
}

/// Show restaurants for [query] (e.g. a category). Clears any filter.
final class RestaurantsRequested extends RestaurantListEvent {
  const RestaurantsRequested(this.query);

  final RestaurantsQuery query;
}

/// Pull-to-refresh: reload what is on screen.
final class RestaurantsRefreshed extends RestaurantListEvent {
  const RestaurantsRefreshed();
}

/// A filter chip was tapped. `null` [index] clears the filter.
final class RestaurantFilterApplied extends RestaurantListEvent {
  const RestaurantFilterApplied({this.index, this.filter});

  final int? index;
  final RestaurantsQuery? filter;
}
