import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OrderDetailsDeliveryCard extends StatelessWidget {
  const OrderDetailsDeliveryCard({
    super.key,
    required this.address,
    required this.paymentMethod,
    this.paymentStatus = '',
  });

  final String address;
  final String paymentMethod;

  /// `PAID`, `REFUNDED`, ...; shown as a chip next to the method.
  final String paymentStatus;

  @override
  Widget build(BuildContext context) {
    final payment = PaymentMethodItem.byValue(paymentMethod);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.deliveredTo, style: context.textTheme.titleMedium),
        SizedBox(height: 12.w),
        CustomContainer(
          color: context.colors.background,
          radiusAll: 16,
          paddingHorizontal: 14.w,
          paddingVertical: 16.w,
          boxShadow: [
            BoxShadow(
              color: context.colors.black.withValues(alpha: 0.03),
              offset: const Offset(0, 1),
              blurRadius: 2,
            ),
          ],
          child: Column(
            children: [
              Row(
                children: [
                  Assets.icons.orderLocataion.svg(),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      address,
                      style: context.textTheme.bodyMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              Divider(height: 28.w, color: context.colors.borderTertiary),
              Row(
                children: [
                  payment?.icon ??
                      Icon(Icons.money, size: 20.r, color: Colors.green),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      payment?.title(context.l10n) ?? paymentMethod,
                      style: context.textTheme.labelLarge,
                    ),
                  ),
                  _PaymentStatusChip(status: paymentStatus),
                ],
              ),
              if (_isRefunded(paymentStatus)) ...[
                SizedBox(height: 10.w),
                Text(
                  context.l10n.refundHandledByTeam,
                  style: context.textTheme.bodySmall.withColor(
                    context.colors.textTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

bool _isRefunded(String status) => status.toUpperCase() == 'REFUNDED';

/// "Paid" or "Refunded"; nothing for other statuses (e.g. cash not yet
/// collected).
class _PaymentStatusChip extends StatelessWidget {
  const _PaymentStatusChip({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status.toUpperCase()) {
      'PAID' => (context.l10n.paymentPaid, context.colors.success),
      'REFUNDED' => (context.l10n.paymentRefunded, context.colors.info),
      _ => (null, null),
    };
    if (label == null || color == null) return const SizedBox.shrink();
    return CustomContainer(
      paddingHorizontal: 10.w,
      paddingVertical: 4.w,
      radiusAll: 36.r,
      color: color.withValues(alpha: 0.1),
      child: Text(label, style: context.textTheme.labelMedium.withColor(color)),
    );
  }
}
