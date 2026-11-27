import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/quantity_button.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';

class CartItemAddOnsWidget extends StatelessWidget {
  const CartItemAddOnsWidget({
    super.key,
    required this.addOns,
    this.onUpdateAddOnQuantity,
  });
  final List<CartAddOn> addOns;
  final void Function(String addOnId, int quantity)? onUpdateAddOnQuantity;

  @override
  Widget build(BuildContext context) {
    if (addOns.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 10.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.w),
        decoration: BoxDecoration(
          color: context.colors.bgSecondary,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 6.w),
              child: Text(
                context.l10n.addOns,
                style: context.textTheme.labelSmall.semiBold.withColor(
                  context.colors.textSecondary,
                ),
              ),
            ),
            ...addOns.map(
              (addOn) => _AddOnRow(
                addOn: addOn,
                onQuantityChanged: (quantity) =>
                    onUpdateAddOnQuantity?.call(addOn.id, quantity),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddOnRow extends StatelessWidget {
  const _AddOnRow({required this.addOn, required this.onQuantityChanged});

  final CartAddOn addOn;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.w),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  addOn.name,
                  style: context.textTheme.labelLarge?.copyWith(fontSize: 13.r),
                ),
                if (addOn.unitPrice > 0)
                  Text(
                    '+৳${(addOn.unitPrice * addOn.quantity).toStringAsFixed(0)}',
                    style: context.textTheme.labelSmall.regular.withColor(
                      context.colors.textTertiary,
                    ),
                  ),
              ],
            ),
          ),
          QuantityButton.small(
            count: addOn.quantity,
            onIncrement: () => onQuantityChanged(addOn.quantity + 1),
            onDecrement: () => onQuantityChanged(addOn.quantity - 1),
          ),
        ],
      ),
    );
  }
}
