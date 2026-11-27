import 'package:cheering/features/food/domain/entities/reels_query.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

/// Query parameters (and cache key input) for the restaurant list request.
extension RestaurantsQueryParams on RestaurantsQuery {
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'limit': limit, 'offset': offset};
    if (lat != null && lat != 0) map['lat'] = lat;
    if (lng != null && lng != 0) map['lng'] = lng;
    if (radius != null) map['radius'] = radius;
    if (cuisine != null) map['cuisine'] = cuisine;
    if (category != null) map['category'] = category;
    if (isOpen != null) map['is_open'] = isOpen;
    if (sort != null) map['sort'] = sort;
    if (maxDeliveryFee != null) map['max_delivery_fee'] = maxDeliveryFee;
    if (minRating != null) map['min_rating'] = minRating;
    if (q != null) map['q'] = q;
    return map;
  }
}

/// Query parameters (and cache key input) for the reels request.
extension ReelsQueryParams on ReelsQuery {
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{'limit': limit, 'offset': offset};
    if (lat != null && lat != 0) map['lat'] = lat;
    if (lng != null && lng != 0) map['lng'] = lng;
    if (restaurantId != null) map['restaurant_id'] = restaurantId;
    if (sort != null) map['sort'] = sort;
    return map;
  }
}
