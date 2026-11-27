import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:cheering/features/food/domain/entities/feed_banner.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/cuisine.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';

@immutable
final class HomeFreeDelivery extends Equatable {
  const HomeFreeDelivery({
    required this.title,
    required this.minOrderAmount,
    this.endsAt,
  });
  final String title;
  final double minOrderAmount;
  final DateTime? endsAt;

  @override
  List<Object?> get props => [title, minOrderAmount, endsAt];
}

@immutable
final class HomeFeed extends Equatable {
  const HomeFeed({
    this.banners = const [],
    this.freeDelivery,
    required this.cuisines,
    required this.categories,
    required this.promoted,
    required this.nearby,
    required this.topRated,
  });
  final List<FeedBanner> banners;
  final HomeFreeDelivery? freeDelivery;
  final List<Cuisine> cuisines;
  final List<FoodCategory> categories;
  final List<Restaurant> promoted;
  final List<Restaurant> nearby;
  final List<Restaurant> topRated;

  @override
  List<Object?> get props => [
    banners,
    freeDelivery,
    cuisines,
    categories,
    promoted,
    nearby,
    topRated,
  ];
}
