import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/home_feed.dart';

enum HomeFeedStatus { initial, loading, success, failure }

@immutable
final class HomeFeedState extends Equatable {
  const HomeFeedState({
    this.status = HomeFeedStatus.initial,
    this.feed,
    this.allCategories,
    this.failure,
  });

  final HomeFeedStatus status;
  final HomeFeed? feed;
  final List<FoodCategory>? allCategories;
  final AppException? failure;

  @override
  List<Object?> get props => [status, feed, allCategories, failure];
}
