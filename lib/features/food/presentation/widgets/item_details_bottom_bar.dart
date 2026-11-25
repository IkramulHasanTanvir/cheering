import 'package:cheering/core/common_widgets/quantity_button.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:cheering/features/food/presentation/bloc/item_details_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ItemDetailsBottomBar extends StatelessWidget {
  const ItemDetailsBottomBar({
    super.key,
    required this.menuItem,
    required this.state,
  });

  final MenuItem menuItem;
  final ItemDetailsState state;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, cartState) {
        final addOnIds = state.selectedAddOns.map((a) => a.id).toList();
        final count =
            cartState.cart?.quantityForConfiguration(
              menuItem.id,
              state.selectedVariant?.id,
              addOnIds,
            ) ??
            0;
        void updateQuantity(int quantity) {
          context.read<CartBloc>().add(
            CartItemAdded(
              AddCartItem(
                menuItemId: menuItem.id,
                quantity: quantity,
                variantId: state.selectedVariant?.id,
                addOnIds: addOnIds,
              ),
            ),
          );
        }

        return Row(
          children: [
            Expanded(
              child: CustomButton(
                onPressed: () => context.push(RoutePaths.cart),
                label: context.l10n.viewCart,
              ),
            ),
            SizedBox(width: 24.w),
            QuantityButton(
              size: QuantityButtonSize.big,
              count: count,
              onIncrement: () => updateQuantity(count + 1),
              onDecrement: () {
                if (count > 0) updateQuantity(count - 1);
              },
            ),
            SizedBox(width: 16.w),
          ],
        );
      },
    );
  }
}
