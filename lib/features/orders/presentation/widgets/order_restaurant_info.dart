import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/app_date_formatter.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/presentation/helpers/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderRestaurantInfo extends StatelessWidget {
  const OrderRestaurantInfo({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final scheduledFor = order.scheduledFor;
    final isScheduled =
        scheduledFor != null && scheduledFor.isAfter(DateTime.now());
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomNetworkImage(
          imageUrl: order.restaurantLogoUrl,
          height: 72.r,
          width: 72.r,
          borderRadius: 12.r,
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order.restaurantName,
                style: context.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: isScheduled
                        ? _ScheduledSubtitle(order: order, at: scheduledFor)
                        : _PlacedSubtitle(order: order),
                  ),
                  if (!isScheduled) _StatusBadge(status: order.status),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "2 items • COD" and a "Scheduled at …" chip.
class _ScheduledSubtitle extends StatelessWidget {
  const _ScheduledSubtitle({required this.order, required this.at});

  final Order order;
  final DateTime at;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 4.w),
        Text(
          '${context.l10n.cartItemCount(order.itemCount)} • '
          '${_paymentTitle(context, order)}',
          style: context.textTheme.bodyMedium.withColor(
            context.colors.textTertiary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 6.w),
        CustomContainer(
          paddingHorizontal: 10.w,
          paddingVertical: 4.w,
          color: context.colors.scheduledBg,
          radiusAll: 36.r,
          child: Text(
            context.l10n.scheduledAt(AppDateFormatter.formatTime(at)),
            style: context.textTheme.labelMedium.withColor(
              context.colors.scheduledPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// "2 items • COD" and when the order was placed.
class _PlacedSubtitle extends StatelessWidget {
  const _PlacedSubtitle({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final placedAt = order.placedAt;
    final date = placedAt == null
        ? ''
        : '${AppDateFormatter.formatDayMonth(placedAt)}, '
              '${AppDateFormatter.formatTime(placedAt)}';
    return Text(
      '${context.l10n.cartItemCount(order.itemCount)} • '
      '${_paymentTitle(context, order)}\n$date',
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: context.textTheme.bodyMedium
          .withColor(context.colors.textTertiary)
          ?.copyWith(height: 1.88),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = OrderStatus.badge(context, status);
    return CustomContainer(
      paddingHorizontal: 12.w,
      paddingVertical: 4.w,
      color: color.withValues(alpha: 0.1),
      radiusAll: 36.r,
      child: Text(
        label,
        style: context.textTheme.labelMedium.withColor(color),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

/// "Cash on delivery" / "Pay online" instead of the backend's `COD` / `EPS`.
String _paymentTitle(BuildContext context, Order order) =>
    PaymentMethodItem.byValue(order.paymentMethod)?.title(context.l10n) ??
    order.paymentMethod;
