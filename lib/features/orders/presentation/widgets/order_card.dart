import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/app_date_formatter.dart';

import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:cheering/features/orders/presentation/widgets/order_restaurant_info.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final isScheduled =
        order.scheduledFor != null &&
        order.scheduledFor!.isAfter(DateTime.now());
    return RepaintBoundary(
      child: CustomContainer(
        onTap: () => context.push(RoutePaths.details(order.id)),
        width: double.infinity,
        paddingAll: 16.w,
        radiusAll: 16,
        bordersColor: context.colors.borderSecondary,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            OrderRestaurantInfo(order: order),
            SizedBox(height: 8.w),
            Divider(color: context.colors.borderSecondary),
            SizedBox(height: 10.w),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '৳${order.grandTotal.toStringAsFixed(2)}',
                    style: context.textTheme.titleMedium.medium,
                  ),
                ),
                if (isScheduled)
                  _buildActionButton(
                    context: context,
                    text: context.l10n.orderIn(
                      AppDateFormatter.formatRemainingTime(order.scheduledFor),
                    ),
                    icon: Icons.access_time,
                  )
                else if (order.status == 'DELIVERED') ...[
                  if (order.canReview)
                    _buildActionButton(
                      context: context,
                      text: context.l10n.rateOrder,
                      onTap: () =>
                          context.push(RoutePaths.rateOrder, extra: order),
                      isPrimary: false,
                    ),
                  SizedBox(width: 8.w),
                  _buildActionButton(
                    context: context,
                    text: context.l10n.orderAgain,
                    onTap: order.restaurantId.isEmpty
                        ? null
                        : () => context.push(
                            RoutePaths.storeDetails(order.restaurantId),
                          ),
                  ),
                ] else if (order.status != 'CANCELLED')
                  _buildActionButton(
                    context: context,
                    text: context.l10n.trackOrder2,
                    onTap: () => context.push(RoutePaths.tracking(order.id)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required String text,
    VoidCallback? onTap,
    bool isPrimary = true,
    IconData? icon,
  }) {
    return CustomContainer(
      onTap: onTap,
      radiusAll: 38.r,
      paddingHorizontal: 12.w,
      paddingVertical: 8.w,
      color: isPrimary ? context.colors.primary : null,
      bordersColor: isPrimary ? null : context.colors.borderSecondary,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: isPrimary
                  ? context.colors.white
                  : context.colors.textPrimary,
              size: 16.r,
            ),
            SizedBox(width: 8.w),
          ],
          Text(
            text,
            style: context.textTheme.labelMedium.semiBold.withColor(
              isPrimary ? context.colors.white : null,
            ),
          ),
        ],
      ),
    );
  }
}
