import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

enum RestaurantListStatus { initial, loading, success, failure }

@immutable
final class RestaurantListState extends Equatable {
  const RestaurantListState({
    this.status = RestaurantListStatus.initial,
    this.restaurants = const [],
    this.failure,
    this.selectedFilterIndex,
    this.baseQuery,
    this.query,
  });

  final RestaurantListStatus status;
  final List<Restaurant> restaurants;
  final AppException? failure;
  final int? selectedFilterIndex;

  /// The query without a filter (e.g. the chosen category).
  final RestaurantsQuery? baseQuery;

  /// What is on screen: [baseQuery] plus the selected filter.
  final RestaurantsQuery? query;

  @override
  List<Object?> get props => [
    status,
    restaurants,
    failure,
    selectedFilterIndex,
    baseQuery,
    query,
  ];
}
