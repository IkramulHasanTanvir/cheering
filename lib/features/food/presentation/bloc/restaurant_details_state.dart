import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';

enum RestaurantDetailsStatus { initial, loading, success, failure }

@immutable
final class RestaurantDetailsState extends Equatable {
  const RestaurantDetailsState({
    this.status = RestaurantDetailsStatus.initial,
    this.restaurant,
    this.menuCategories = const [],
    this.failure,
  });

  final RestaurantDetailsStatus status;
  final Restaurant? restaurant;
  final List<MenuCategory> menuCategories;
  final AppException? failure;

  /// Menu sections with their available items; empty sections are hidden.
  List<MenuCategory> get validMenuCategories => [
    for (final category in menuCategories)
      if (category.items.where((item) => item.isAvailable).toList()
          case final items when items.isNotEmpty)
        MenuCategory(
          id: category.id,
          name: category.name,
          sortOrder: category.sortOrder,
          items: items,
        ),
  ];

  RestaurantDetailsState copyWith({
    RestaurantDetailsStatus? status,
    Restaurant? restaurant,
    List<MenuCategory>? menuCategories,
    AppException? failure,
  }) => RestaurantDetailsState(
    status: status ?? this.status,
    restaurant: restaurant ?? this.restaurant,
    menuCategories: menuCategories ?? this.menuCategories,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, restaurant, menuCategories, failure];
}
