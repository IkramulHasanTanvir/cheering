import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/food/food_routes.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/food_category.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/features/food/domain/entities/restaurants_query.dart';

class FoodCategoriesWidget extends StatelessWidget {
  const FoodCategoriesWidget({super.key, required this.category});

  final FoodCategory category;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push(
          RoutePaths.restaurantList,
          extra: RestaurantListArgs(
            title: category.name,
            params: RestaurantsQuery(category: category.slug),
          ),
        );
      },
      child: CustomContainer(
        width: 74.w,
        height: 90.w,
        color: Colors.transparent,
        child: Column(
          children: [
            CustomContainer(
              width: 68.r,
              height: 68.r,
              radiusAll: 48.r,
              alignment: Alignment.center,
              boxShadow: [
                const BoxShadow(blurRadius: 6, color: Colors.transparent),
              ],
              child: CustomNetworkImage(
                width: 50.r,
                height: 50.r,
                fit: BoxFit.contain,
                imageUrl: category.imageUrl,
                fallbackAsset: Assets.icons.menu.svg(),
              ),
            ),

            SizedBox(height: 4.w),

            SizedBox(
              width: 74.w,
              height: 16.w,
              child: Text(
                category.name,
                style: context.textTheme.labelLarge,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SeeAllCategoriesWidget extends StatelessWidget {
  const SeeAllCategoriesWidget({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CustomContainer(
        verticalMargin: 4.w,
        width: 32.r,
        height: 32.r,
        shape: BoxShape.circle,
        alignment: Alignment.center,
        color: context.colors.primary.withValues(alpha: 0.08),
        child: Icon(
          Icons.arrow_forward_rounded,
          size: 18.r,
          color: context.colors.primary,
        ),
      ),
    );
  }
}
