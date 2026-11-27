import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderDetailsBillCard extends StatelessWidget {
  const OrderDetailsBillCard({super.key, required this.order});

  final OrderDetail order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.billDetails, style: context.textTheme.titleMedium),
        SizedBox(height: 12.w),
        CustomContainer(
          color: context.colors.background,
          radiusAll: 16,
          boxShadow: [
            BoxShadow(
              color: context.colors.black.withValues(alpha: 0.03),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
          child: Column(
            children: [
              _BillLine(
                l10n.itemTotal,
                '৳${order.itemTotal.toStringAsFixed(0)}',
              ),
              if (order.deliveryFee > 0)
                _BillLine(
                  l10n.deliveryFee,
                  '৳${order.deliveryFee.toStringAsFixed(0)}',
                ),
              if (order.packagingFee > 0)
                _BillLine(
                  l10n.packagingFee,
                  '৳${order.packagingFee.toStringAsFixed(0)}',
                ),
              if (order.taxAmount > 0)
                _BillLine(l10n.tax, '৳${order.taxAmount.toStringAsFixed(0)}'),
              if (order.platformFee > 0)
                _BillLine(
                  l10n.platformFee,
                  '৳${order.platformFee.toStringAsFixed(0)}',
                ),
              if (order.tip > 0)
                _BillLine(l10n.riderTip, '৳${order.tip.toStringAsFixed(0)}'),
              if (order.discount > 0)
                _BillLine(
                  l10n.discount,
                  '-৳${order.discount.toStringAsFixed(0)}',
                  valueColor: context.colors.bgSuccessSecondary,
                ),
              _BillLine(
                l10n.piecesCount(order.itemCount),
                '৳${order.grandTotal.toStringAsFixed(0)}',
                valueColor: context.colors.primary,
                fontWeight: FontWeight.w600,
                showDivider: false,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BillLine extends StatelessWidget {
  const _BillLine(
    this.title,
    this.amount, {
    this.valueColor,
    this.fontWeight,
    this.showDivider = true,
  });

  final String title;
  final String amount;
  final Color? valueColor;
  final FontWeight? fontWeight;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      paddingAll: 16.w,
      border: showDivider
          ? Border(bottom: BorderSide(color: context.colors.borderTertiary))
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: fontWeight ?? FontWeight.w400,
            ),
          ),
          Text(
            amount,
            style: context.textTheme.titleSmall
                .withColor(valueColor ?? context.colors.textPrimary)
                ?.copyWith(fontWeight: fontWeight ?? FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
