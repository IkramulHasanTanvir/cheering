import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:cheering/features/food/presentation/widgets/animated_promotion_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class RestaurantCardWidget extends StatelessWidget {
  const RestaurantCardWidget({
    super.key,
    required this.restaurant,
    this.isFavorite,
    this.onFavoriteTap,
  });

  final Restaurant restaurant;
  final bool? isFavorite;
  final VoidCallback? onFavoriteTap;

  @override
  Widget build(BuildContext context) {
    final isFreeDelivery = restaurant.deliveryFee <= 0;
    final hasPromos =
        restaurant.promotions != null && restaurant.promotions!.isNotEmpty;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!restaurant.isOpen) {
          ToastMessageHelper.show(context.l10n.thisRestaurantIsCurrentlyClosed);
          return;
        }
        context.push(RoutePaths.storeDetails(restaurant.id), extra: restaurant);
      },
      child: SizedBox(
        width: 174.w,
        height: 196.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CustomNetworkImage(
                  height: 124.w,
                  width: double.maxFinite,
                  borderRadius: 12.r,
                  imageUrl: restaurant.logoUrl,
                ),
                if (!restaurant.isOpen)
                  Positioned.fill(
                    child: CustomContainer(
                      alignment: Alignment.center,
                      radiusAll: 12.r,
                      color: context.colors.black.withValues(alpha: 0.7),
                      child: Center(
                        child: Text(
                          context.l10n.closedForNow,
                          style: context.textTheme.titleSmall.withColor(
                            context.colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                if (hasPromos && restaurant.isOpen)
                  Positioned(
                    top: 8.w,
                    left: 8.w,
                    child: AnimatedPromotionBadge(
                      promotions: restaurant.promotions!,
                    ),
                  ),
                Positioned(
                  top: 8.w,
                  right: 8.w,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onFavoriteTap,
                    child: CustomContainer(
                      alignment: Alignment.center,
                      height: 28.w,
                      width: 28.w,
                      shape: BoxShape.circle,
                      color: context.colors.black.withValues(alpha: 0.1),
                      child: Icon(
                        (isFavorite ?? restaurant.isFavorite) == true
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: (isFavorite ?? restaurant.isFavorite) == true
                            ? context.colors.primary
                            : context.colors.white,
                        size: 16.r,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: 10.w),
              child: Text(
                restaurant.name,
                style: context.textTheme.labelLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            RichText(
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(
                  height: 1.55,
                  fontSize: 12.r,
                  color: context.colors.textTertiary,
                ),
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.directions_bike,
                      color: isFreeDelivery
                          ? context.colors.success
                          : context.colors.iconSecondary,
                      size: 12.r,
                    ),
                  ),
                  TextSpan(
                    text: isFreeDelivery
                        ? ' Free Delivery '
                        : ' ৳${restaurant.deliveryFee.toStringAsFixed(0)} ',
                    style: isFreeDelivery
                        ? TextStyle(
                            color: context.colors.success,
                            fontWeight: FontWeight.w600,
                          )
                        : null,
                  ),
                  const TextSpan(text: '•'),
                  TextSpan(
                    text: context.l10n.distanceLine(restaurant.distanceKm),
                  ),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.star,
                      color: context.colors.ratingColor,
                      size: 12.r,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' ${restaurant.ratingAvg} (${restaurant.ratingCount}) ',
                  ),
                  const TextSpan(text: '•'),
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      Icons.access_time,
                      color: context.colors.iconSecondary,
                      size: 12.r,
                    ),
                  ),
                  TextSpan(
                    text: context.l10n.prepTime(restaurant.avgPrepTimeMins),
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
