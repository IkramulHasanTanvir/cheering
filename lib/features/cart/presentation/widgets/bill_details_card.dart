import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BillDetailsCard extends StatelessWidget {
  const BillDetailsCard({
    super.key,
    required this.itemTotal,
    required this.itemCount,
    this.minOrderAmount = 0,
    this.deliveryFee,
    this.deliveryDiscount,
    this.priorityFee,
    this.taxAmount,
    this.platformFee,
    this.discount,
    this.tip,
    this.grandTotal,
  });
  final double itemTotal;
  final int itemCount;
  final double minOrderAmount;
  final double? deliveryFee;
  final double? deliveryDiscount;
  final double? priorityFee;
  final double? taxAmount;
  final double? platformFee;
  final double? discount;
  final double? tip;
  final double? grandTotal;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 16.w),
          child: Text(
            context.l10n.billDetails,
            style: context.textTheme.titleMedium,
          ),
        ),
        SizedBox(height: 12.w),
        CustomContainer(
          radiusAll: 16.r,
          horizontalMargin: 16.r,
          color: context.colors.background,
          boxShadow: [
            BoxShadow(
              color: context.colors.black.withValues(alpha: 0.03),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
          child: Column(
            children: [
              if (grandTotal == null) _BillRow(l10n.totalItems, '$itemCount'),
              if (grandTotal == null && minOrderAmount > 0)
                _BillRow(
                  l10n.minOrderAmount,
                  '৳${minOrderAmount.toStringAsFixed(0)}',
                ),
              _BillRow(
                grandTotal != null ? l10n.itemTotal : l10n.subtotal,
                '৳${itemTotal.toStringAsFixed(0)}',
                valueColor: grandTotal != null
                    ? context.colors.textPrimary
                    : context.colors.primary,
              ),
              if (deliveryFee != null)
                _BillRow(
                  l10n.deliveryFee,
                  deliveryFee! == 0
                      ? l10n.free
                      : '৳${deliveryFee!.toStringAsFixed(0)}',
                  valueColor: deliveryFee! == 0 ? context.colors.success : null,
                ),
              if (deliveryDiscount != null && deliveryDiscount! > 0)
                _BillRow(
                  l10n.deliveryDiscount,
                  '-৳${deliveryDiscount!.toStringAsFixed(0)}',
                ),
              if (priorityFee != null && priorityFee! > 0)
                _BillRow(
                  l10n.priorityFee,
                  '৳${priorityFee!.toStringAsFixed(0)}',
                ),
              if (taxAmount != null && taxAmount! > 0)
                _BillRow(l10n.tax, '৳${taxAmount!.toStringAsFixed(0)}'),
              if (platformFee != null && platformFee! > 0)
                _BillRow(
                  l10n.platformFee,
                  '৳${platformFee!.toStringAsFixed(0)}',
                ),
              if (tip != null && tip! > 0)
                _BillRow(l10n.riderTip, '৳${tip!.toStringAsFixed(0)}'),
              if (discount != null && discount! > 0)
                _BillRow(
                  l10n.discount,
                  '-৳${discount!.toStringAsFixed(0)}',
                  valueColor: context.colors.success,
                ),
              if (grandTotal != null)
                _BillRow(
                  l10n.grandTotal,
                  '৳${grandTotal!.toStringAsFixed(0)}',
                  valueColor: context.colors.primary,
                  fontWeight: FontWeight.w600,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow(this.title, this.amount, {this.fontWeight, this.valueColor});

  final String title;
  final String amount;
  final FontWeight? fontWeight;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      paddingAll: 16.r,
      border: Border(bottom: BorderSide(color: context.colors.borderTertiary)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: context.textTheme.titleSmall
                .withColor(context.colors.textPrimary)
                ?.copyWith(fontWeight: fontWeight ?? FontWeight.w400),
          ),
          Text(
            amount,
            style: context.textTheme.titleSmall
                .withColor(valueColor ?? context.colors.textPrimary)
                ?.copyWith(fontWeight: fontWeight ?? FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
