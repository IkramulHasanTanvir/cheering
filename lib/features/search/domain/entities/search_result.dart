import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/features/food/food_domain.dart';

@immutable
final class SearchResult extends Equatable {
  const SearchResult({
    required this.restaurants,
    required this.items,
    required this.categories,
  });
  final List<Restaurant> restaurants;
  final List<MenuItem> items;
  final List<FoodCategory> categories;

  bool get isEmpty =>
      categories.isEmpty && restaurants.isEmpty && items.isEmpty;

  @override
  List<Object?> get props => [restaurants, items, categories];
}
