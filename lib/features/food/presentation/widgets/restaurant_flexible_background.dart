import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/core/common_widgets/common_details_actions.dart';
import 'package:cheering/features/food/presentation/widgets/restaurant_tags_row.dart';
import 'package:share_plus/share_plus.dart';

class RestaurantFlexibleBackground extends StatelessWidget {
  const RestaurantFlexibleBackground({super.key, required this.restaurant});
  final Restaurant? restaurant;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CustomNetworkImage(
          height: 220.w,
          width: double.maxFinite,
          imageUrl: restaurant?.logoUrl ?? restaurant?.coverImageUrl,
        ),
        Positioned(
          top: 190.w,
          right: 0,
          left: 0,
          child: _DetailsHeader(restaurant: restaurant),
        ),
        Positioned(
          top: kToolbarHeight,
          left: 16.w,
          child: CommonActionIcon(
            icon: Assets.icons.arrowBack.path,
            onTap: () => context.pop(),
          ),
        ),
        Positioned(
          top: kToolbarHeight,
          right: 16.w,
          child: BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, favState) {
              final isFav =
                  restaurant != null &&
                  favState.isFavorite(
                    restaurant!.id,
                    fallback: restaurant!.isFavorite,
                  );
              return CommonDetailsActions(
                isFavorite: isFav,
                onShareTap: () => _shareRestaurant(context),
                onLoveTap: () {
                  if (restaurant != null) {
                    context.read<FavoritesBloc>().add(
                      FavoriteToggled(restaurant!),
                    );
                  }
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _shareRestaurant(BuildContext context) {
    if (restaurant == null) return;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    final storeLink =
        'https://cheeringshop.online/store-details/${restaurant!.id}';
    final shareText = context.l10n.shareRestaurant(restaurant!.name, storeLink);

    SharePlus.instance.share(
      ShareParams(
        text: shareText,
        subject: restaurant!.name,
        sharePositionOrigin: origin,
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({required this.restaurant});

  final Restaurant? restaurant;

  @override
  Widget build(BuildContext context) {
    final isFreeDelivery = (restaurant?.deliveryFee ?? 1) <= 0;

    return CustomContainer(
      color: context.colors.background,
      topRightRadius: 32.r,
      topLeftRadius: 32.r,
      paddingVertical: 24.w,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            restaurant?.name ?? '',
            style: context.textTheme.titleLarge.semiBold,
          ).horizontal(16.w),
          SizedBox(height: 4.w),

          Text(
            restaurant?.cuisineTypes.join(' · ') ?? '',
            style: context.textTheme.bodySmall.withColor(
              context.colors.textTertiary,
            ),
          ).horizontal(16.w),
          SizedBox(height: 8.w),

          // Stats Row
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: context.textTheme.bodySmall.withColor(
                context.colors.textSecondary,
              ),
              children: [
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(
                    Icons.star,
                    color: context.colors.ratingColor,
                    size: 14.r,
                  ),
                ),
                TextSpan(
                  text: ' ${restaurant?.ratingAvg ?? 0} ',
                  style: TextStyle(color: context.colors.textPrimary),
                ),
                TextSpan(
                  text: context.l10n.ratingCountLabel(
                    restaurant?.ratingCount ?? 0,
                  ),
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(
                    Icons.access_time,
                    color: context.colors.iconSecondary,
                    size: 14.r,
                  ),
                ),
                TextSpan(
                  text: context.l10n.prepTimePadded(
                    restaurant?.avgPrepTimeMins ?? 0,
                  ),
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(
                    Icons.directions_bike,
                    color: isFreeDelivery
                        ? context.colors.success
                        : context.colors.iconSecondary,
                    size: 14.r,
                  ),
                ),
                TextSpan(
                  text:
                      '  ${isFreeDelivery ? context.l10n.free : '৳${restaurant?.deliveryFee.toStringAsFixed(0) ?? 0}'}'
                      ' · ${context.l10n.distanceKm(restaurant?.distanceKm ?? 0.0)}',
                  style: isFreeDelivery
                      ? TextStyle(
                          color: context.colors.success,
                          fontWeight: FontWeight.w600,
                        )
                      : null,
                ),
              ],
            ),
          ).horizontal(16.w),
          SizedBox(height: 12.w),

          RestaurantTagsRow(restaurant: restaurant),
        ],
      ),
    );
  }
}
