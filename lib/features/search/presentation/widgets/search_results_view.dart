import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/common_widgets.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/search/domain/entities/search_result.dart';
import 'package:cheering/features/search/presentation/widgets/search_dish_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SearchResultsView extends StatelessWidget {
  const SearchResultsView({
    super.key,
    required this.query,
    required this.result,
    required this.onCategoryTap,
  });

  final String query;
  final SearchResult result;
  final ValueChanged<FoodCategory> onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (result.categories.isNotEmpty) ...[
          SizedBox(height: 8.w),
          SizedBox(
            height: 40.w,
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              scrollDirection: Axis.horizontal,
              itemCount: result.categories.length,
              separatorBuilder: (_, _) => SizedBox(width: 8.w),
              itemBuilder: (context, index) {
                final category = result.categories[index];
                return CustomFilterChip(
                  label: category.name,
                  isSelected:
                      query.trim().toLowerCase() == category.name.toLowerCase(),
                  onTap: () => onCategoryTap(category),
                );
              },
            ),
          ),
        ],
        if (result.restaurants.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 4.w),
            child: Text(
              context.l10n.restaurants,
              style: context.textTheme.titleSmall,
            ),
          ),
          for (var index = 0; index < result.restaurants.length; index++)
            CustomItemAnimator(
              index: index,
              animationType: CustomItemAnimationType.slide,
              child: HRestaurantCardWidget(
                restaurant: result.restaurants[index],
              ),
            ),
        ],
        if (result.items.isNotEmpty) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 4.w),
            child: Text(
              context.l10n.dishes,
              style: context.textTheme.titleSmall,
            ),
          ),
          for (var index = 0; index < result.items.length; index++)
            CustomItemAnimator(
              index: index,
              animationType: CustomItemAnimationType.slide,
              child: SearchDishTile(item: result.items[index]),
            ),
        ],
        SizedBox(height: 24.w),
      ],
    );
  }
}
