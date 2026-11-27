import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/app_date_formatter.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/presentation/helpers/order_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderDetailsItemsCard extends StatelessWidget {
  const OrderDetailsItemsCard({super.key, required this.order});

  final OrderDetail order;

  @override
  Widget build(BuildContext context) {
    final (statusLabel, statusColor) = OrderStatus.badge(context, order.status);
    final isScheduled =
        order.scheduledFor != null &&
        order.scheduledFor!.isAfter(DateTime.now());

    return CustomContainer(
      color: context.colors.background,
      radiusAll: 12.r,
      paddingAll: 12.w,
      boxShadow: [
        BoxShadow(
          color: context.colors.black.withValues(alpha: 0.02),
          offset: const Offset(0, 1),
          blurRadius: 2,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 14.w),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    order.restaurantName,
                    style: context.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isScheduled)
                  CustomContainer(
                    paddingHorizontal: 10.w,
                    paddingVertical: 4.w,
                    color: context.colors.scheduledBg,
                    radiusAll: 36.r,
                    child: Text(
                      context.l10n.scheduledAt(
                        AppDateFormatter.formatTime(order.scheduledFor!),
                      ),
                      style: context.textTheme.labelMedium.withColor(
                        context.colors.scheduledPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                else
                  CustomContainer(
                    paddingHorizontal: 12.w,
                    paddingVertical: 4.w,
                    color: statusColor.withValues(alpha: 0.1),
                    radiusAll: 36.r,
                    child: Text(
                      statusLabel,
                      style: context.textTheme.labelMedium.withColor(
                        statusColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Padding(
              padding: EdgeInsets.only(top: 6.w),
              child: Text(
                _orderMeta(context.l10n),
                style: context.textTheme.bodySmall.withColor(
                  context.colors.textSecondary,
                ),
              ),
            ),
          ),
          SizedBox(height: 16.w),
          Column(
            spacing: 16.w,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(
              order.items.length,
              (index) => _ItemRow(item: order.items[index]),
            ),
          ),
        ],
      ),
    );
  }

  String _orderMeta(AppLocalizations l10n) {
    final id = order.orderNumber > 0 ? '#${order.orderNumber}' : '';
    final date = _placedLabel(order.placedAt, l10n);
    if (id.isEmpty) return date;
    if (date.isEmpty) return l10n.orderNumberLabel(id);
    return '${l10n.orderNumberLabel(id)} • $date';
  }

  String _placedLabel(DateTime? date, AppLocalizations l10n) {
    if (date == null) return '';
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final time = AppDateFormatter.formatTime(date);
    return isToday
        ? l10n.todayAt(time)
        : '${AppDateFormatter.formatDayMonth(date)}, $time';
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    final extras = [
      if (item.variantName != null && item.variantName!.isNotEmpty)
        item.variantName!,
      ...item.addOnNames,
    ].join(' • ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomNetworkImage(
          imageUrl: item.imageUrl,
          height: 66.r,
          width: 66.r,
          borderRadius: 12.r,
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
              if (extras.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 2.w),
                  child: Text(
                    extras,
                    style: context.textTheme.bodySmall.withColor(
                      context.colors.textTertiary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              Padding(
                padding: EdgeInsets.only(top: 4.w),
                child: Text(
                  '৳${item.lineTotal.toStringAsFixed(0)}',
                  style: context.textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
