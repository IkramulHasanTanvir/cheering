import 'package:cheering/features/food/food_routes.dart';
import 'package:cheering/features/food/presentation/widgets/restaurant_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:go_router/go_router.dart';
import 'package:cheering/core/helpers/bottom_sheet_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';
import 'package:cheering/features/food/presentation/bloc/home_feed_bloc.dart';
import 'package:cheering/features/food/presentation/widgets/all_categories_bottom_sheet.dart';
import 'package:cheering/features/food/presentation/widgets/food_categories_widget.dart';
import 'package:cheering/features/food/presentation/widgets/super_deals_card.dart';

const int _kMaxVisibleCategories = 10;

class CategoriesSection extends StatelessWidget {
  const CategoriesSection({super.key, required this.categories});

  final List<FoodCategory> categories;

  @override
  Widget build(BuildContext context) {
    final showSeeAll = categories.length > _kMaxVisibleCategories;
    final itemCount = showSeeAll
        ? _kMaxVisibleCategories + 1
        : categories.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 98.w,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: itemCount,
            separatorBuilder: (_, _) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              if (showSeeAll && index == _kMaxVisibleCategories) {
                return SeeAllCategoriesWidget(
                  onTap: () {
                    BottomSheetHelper.showSheet(
                      context: context,
                      child: BlocProvider.value(
                        value: context.read<HomeFeedBloc>(),
                        child: const AllCategoriesBottomSheet(),
                      ),
                    );
                  },
                );
              }

              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.w),
                child: CustomItemAnimator(
                  index: index,
                  child: FoodCategoriesWidget(category: categories[index]),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 24.w),
      ],
    );
  }
}

// SuperDealsSection
class SuperDealsSection extends StatelessWidget {
  const SuperDealsSection({super.key, required this.promoted});

  final List<Restaurant> promoted;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeaderWidget(
          title: context.l10n.topSellers,
          onTap: () {
            context.push(
              RoutePaths.restaurantList,
              extra: RestaurantListArgs(
                title: context.l10n.todaySDeals,
                params: const RestaurantsQuery(sort: 'offers'),
              ),
            );
          },
        ).horizontal(16.w),
        SizedBox(height: 10.w),
        SizedBox(
          height: 204.w,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: promoted.length,
            separatorBuilder: (_, _) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              return CustomItemAnimator(
                index: index,
                child: RestaurantCardWidget(restaurant: promoted[index]),
              );
            },
          ),
        ),
        SizedBox(height: 28.w),
      ],
    );
  }
}

// Nearby
class NearbyRestaurantsSection extends StatelessWidget {
  const NearbyRestaurantsSection({super.key, required this.nearby});

  final List<Restaurant> nearby;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeaderWidget(
          title: context.l10n.foodNear,
          onTap: () {
            context.push(
              RoutePaths.restaurantList,
              extra: RestaurantListArgs(
                title: context.l10n.foodNear,
                params: const RestaurantsQuery(radius: 5000),
              ),
            );
          },
        ).horizontal(16.w),
        SizedBox(height: 10.w),
        SizedBox(
          height: 228.w,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: nearby.length,
            separatorBuilder: (_, _) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.w),
                child: CustomItemAnimator(
                  index: index,
                  child: SuperDealsCard(restaurant: nearby[index]),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 28.w),
      ],
    );
  }
}

class TopRestaurantsSection extends StatelessWidget {
  const TopRestaurantsSection({super.key, required this.topRated});

  final List<Restaurant> topRated;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionHeaderWidget(
          title: context.l10n.topRestaurants,
          onTap: () {
            context.push(
              RoutePaths.restaurantList,
              extra: RestaurantListArgs(
                title: context.l10n.topRestaurants,
                params: const RestaurantsQuery(minRating: 4.0),
              ),
            );
          },
        ).horizontal(16.w),
        SizedBox(height: 10.w),
        SizedBox(
          height: 204.w,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            scrollDirection: Axis.horizontal,
            itemCount: topRated.length,
            separatorBuilder: (_, _) => SizedBox(width: 12.w),
            itemBuilder: (context, index) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 4.w),
                child: CustomItemAnimator(
                  index: index,
                  child: RestaurantCardWidget(restaurant: topRated[index]),
                ),
              );
            },
          ),
        ),

        SizedBox(height: 18.w),
      ],
    );
  }
}
