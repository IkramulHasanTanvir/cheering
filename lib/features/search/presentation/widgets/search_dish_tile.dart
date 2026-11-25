import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/food.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class SearchDishTile extends StatelessWidget {
  const SearchDishTile({super.key, required this.item});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(RoutePaths.itemDetails, extra: item),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomNetworkImage(
              width: 66.r,
              height: 66.r,
              borderRadius: 12.r,
              imageUrl: item.imageUrl,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: context.textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item.restaurantName != null &&
                      item.restaurantName!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 2.w),
                      child: Text(
                        item.restaurantName!,
                        style: context.textTheme.bodySmall.withColor(
                          context.colors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.only(top: 8.w),
                    child: Text(
                      '৳${item.basePrice.toStringAsFixed(0)}',
                      style: context.textTheme.titleSmall.bold.withColor(
                        context.colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
