import 'package:cheering/features/food/domain/entities/restaurant.dart';

sealed class RestaurantDetailsEvent {
  const RestaurantDetailsEvent();
}

/// Open a restaurant by [id], or with the [restaurant] already shown in a
/// list so the header can render immediately.
final class RestaurantDetailsRequested extends RestaurantDetailsEvent {
  const RestaurantDetailsRequested({this.id, this.restaurant})
    : assert(id != null || restaurant != null, 'Need an id or a restaurant');

  final String? id;
  final Restaurant? restaurant;
}
