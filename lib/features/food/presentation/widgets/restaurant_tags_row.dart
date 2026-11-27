import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/food/domain/entities/restaurant.dart';

class RestaurantTagsRow extends StatelessWidget {
  const RestaurantTagsRow({super.key, required this.restaurant});
  final Restaurant? restaurant;

  @override
  Widget build(BuildContext context) {
    final isOpen = restaurant?.isOpen ?? true;
    final hasPromos =
        restaurant?.promotions != null && restaurant!.promotions!.isNotEmpty;

    if (isOpen && !hasPromos) {
      return const SizedBox.shrink();
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          if (!isOpen) ...[
            _Tag(
              icon: Icons.access_time_filled,
              text: context.l10n.closedForNow2,
              color: context.colors.error,
              bgColor: context.colors.error.withValues(alpha: 0.1),
            ),
            if (hasPromos) SizedBox(width: 12.w),
          ],
          if (hasPromos)
            CustomMenuContainer(
              items: restaurant!.promotions!
                  .map((e) => e.displayDiscount)
                  .toList(),
              onSelected: (selectedPromo) {},
              child: _Tag(
                icon: Icons.local_offer_outlined,
                text: restaurant!.promotions!.first.displayDiscount,
                color: context.colors.primary,
                bgColor: context.colors.primary.withValues(alpha: 0.1),
              ),
            ),
        ],
      ).horizontal(16.w),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({
    required this.icon,
    required this.text,
    required this.color,
    required this.bgColor,
  });

  final IconData icon;
  final String text;
  final Color color;
  final Color bgColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.w),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14.r),
          SizedBox(width: 6.w),
          Text(
            text,
            style: context.textTheme.labelMedium.semiBold.withColor(color),
          ),
        ],
      ),
    );
  }
}
