import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_event.dart';
import 'package:go_router/go_router.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/cart/presentation/widgets/cart_item_widget.dart';

class CartItemContainer extends StatelessWidget {
  const CartItemContainer({super.key, required this.cart, this.onUpdateItem});
  final Cart cart;
  final Function(AddCartItem)? onUpdateItem;

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      horizontalMargin: 16.w,
      paddingAll: 12.r,
      radiusAll: 12.r,
      boxShadow: [
        BoxShadow(
          color: context.colors.black.withValues(alpha: 0.03),
          blurRadius: 2,
          offset: const Offset(0, 1),
        ),
      ],
      color: context.colors.background,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                cart.restaurantName ?? 'Restaurant',
                style: context.textTheme.titleMedium,
              ),
              Text(
                context.l10n.itemsCount(cart.itemCount),
                style: context.textTheme.bodyMedium.withColor(
                  context.colors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.w),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: cart.items.length,
            separatorBuilder: (context, index) => SizedBox(height: 16.w),
            itemBuilder: (context, index) {
              final item = cart.items[index];
              return CustomItemAnimator(
                index: index,
                child: CartItemWidget(
                  item: item,
                  onIncrement: () {
                    context.read<CartBloc>().add(
                      CartItemQuantityChanged(
                        lineId: item.lineId,
                        quantity: item.quantity + 1,
                      ),
                    );
                  },
                  onDecrement: () {
                    context.read<CartBloc>().add(
                      CartItemQuantityChanged(
                        lineId: item.lineId,
                        quantity: item.quantity - 1,
                      ),
                    );
                  },
                  onUpdateAddOnQuantity: (addOnId, quantity) {
                    context.read<CartBloc>().add(
                      CartAddOnQuantityChanged(
                        item: item,
                        addOnId: addOnId,
                        quantity: quantity,
                      ),
                    );
                  },
                  onRemove: () {
                    context.read<CartBloc>().add(CartItemRemoved(item.lineId));
                  },
                ),
              );
            },
          ),
          SizedBox(height: 18.w),

          DottedBorderWidget(
            child: CustomButton(
              backgroundColor: Colors.transparent,
              fontSize: 14.w,
              fontWeight: FontWeight.w600,
              borderRadius: 12.r,
              prefixIcon: Icon(
                Icons.add,
                color: context.colors.primary,
                size: 14.r,
              ),
              foregroundColor: context.colors.primary,
              onPressed: () {
                if (cart.restaurantId != null) {
                  final dummyRestaurant = Restaurant.stub(
                    id: cart.restaurantId!,
                    name: cart.restaurantName ?? '',
                    minOrderAmount: cart.minOrderAmount,
                    isOpen: cart.restaurantIsOpen,
                  );
                  context.push(
                    RoutePaths.storeDetails(dummyRestaurant.id),
                    extra: dummyRestaurant,
                  );
                }
              },
              label: context.l10n.addMoreItems,
            ),
          ),
        ],
      ),
    );
  }
}
