import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/quantity_button.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';

class CartItemWidget extends StatelessWidget {
  const CartItemWidget({
    super.key,
    required this.item,
    this.onIncrement,
    this.onDecrement,
    this.onUpdateAddOnQuantity,
    this.onRemove,
    this.onUpdateItem,
  });
  final CartItem item;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final void Function(String addOnId, int quantity)? onUpdateAddOnQuantity;
  final VoidCallback? onRemove;
  final Function(AddCartItem)? onUpdateItem;

  @override
  Widget build(BuildContext context) {
    final addOnLabel = item.addOns.isNotEmpty
        ? item.addOns
              .map((a) => a.name)
              .join(', ') // field name tomar model onujayi
        : item.addOnNames.join(', ');

    final subtitle = [
      if (item.variantName != null) item.variantName!,
      if (addOnLabel.isNotEmpty) addOnLabel,
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomNetworkImage(
              borderRadius: 12.r,
              imageUrl: item.imageUrl ?? '',
              width: 66.w,
              height: 66.w,
              fit: BoxFit.cover,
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
                  if (item.variantName != null || (item.addOnNames.isNotEmpty))
                    Padding(
                      padding: EdgeInsets.only(top: 2.w, bottom: 2.w),
                      child: Text(
                        subtitle,
                        style: context.textTheme.bodySmall.withColor(
                          context.colors.textTertiary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '৳${item.unitPrice.toStringAsFixed(0)}',
                          style: context.textTheme.labelLarge,
                        ),
                      ),
                      QuantityButton(
                        count: item.quantity,
                        onIncrement: () {
                          if (onIncrement != null) {
                            onIncrement!();
                          } else if (onUpdateItem != null) {
                            onUpdateItem!(
                              AddCartItem(
                                menuItemId: item.menuItemId,
                                variantId: item.variantId,
                                addOnIds: item.addOnIds,
                                quantity: item.quantity + 1,
                                notes: item.notes,
                              ),
                            );
                          }
                        },
                        onDecrement: () {
                          if (onDecrement != null) {
                            onDecrement!();
                          } else if (onUpdateItem != null) {
                            onUpdateItem!(
                              AddCartItem(
                                menuItemId: item.menuItemId,
                                variantId: item.variantId,
                                addOnIds: item.addOnIds,
                                quantity: item.quantity - 1,
                                notes: item.notes,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        // if (item.addOns.isNotEmpty)
        //   CartItemAddOnsWidget(
        //     addOns: item.addOns,
        //     onUpdateAddOnQuantity: onUpdateAddOnQuantity,
        //   ),
      ],
    );
  }
}
