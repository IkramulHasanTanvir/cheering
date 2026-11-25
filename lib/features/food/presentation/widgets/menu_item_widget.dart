import 'package:cheering/core/theme/app_text_theme.dart';
import 'package:cheering/core/common_widgets/quantity_button.dart';
import 'package:cheering/core/helpers/fly_to_cart.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/food/domain/entities/menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class MenuItemWidget extends StatefulWidget {
  const MenuItemWidget({
    super.key,
    this.menuItem,
    this.isRestaurantOpen = true,
  });
  final MenuItem? menuItem;
  final bool isRestaurantOpen;

  @override
  State<MenuItemWidget> createState() => _MenuItemWidgetState();
}

class _MenuItemWidgetState extends State<MenuItemWidget> {
  final GlobalKey _imageKey = GlobalKey();

  MenuItem? get menuItem => widget.menuItem;

  void _fly() {
    final imageContext = _imageKey.currentContext;
    final url = menuItem?.imageUrl;
    if (!mounted || imageContext == null || url == null || url.isEmpty) return;

    FlyToCartScope.maybeOf(context)?.fly(
      from: imageContext,
      child: CustomNetworkImage(
        width: 66.r,
        height: 66.r,
        borderRadius: 12.r,
        imageUrl: url,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (menuItem != null && !menuItem!.isAvailable) {
      return const SizedBox.shrink();
    }

    final isLoggedIn = context.read<AppRouterNotifier>().isAuthenticated;
    final hasVariants = menuItem?.variants?.isNotEmpty ?? false;
    final hasAddOns = menuItem?.addOns?.isNotEmpty ?? false;
    final hasOptions = hasVariants || hasAddOns;

    return CustomContainer(
      onTap: () {
        if (!widget.isRestaurantOpen) {
          ToastMessageHelper.show(context.l10n.thisRestaurantIsCurrentlyClosed);
          return;
        }
        if (isLoggedIn && hasOptions) {
          context.push(RoutePaths.itemDetails, extra: menuItem);
        }
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KeyedSubtree(
              key: _imageKey,
              child: CustomNetworkImage(
                width: 66.r,
                height: 66.r,
                borderRadius: 12.r,
                imageUrl: menuItem?.imageUrl,
              ),
            ),
            SizedBox(width: 12.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 2.w),
                    child: Text(
                      menuItem?.name ?? '',
                      style: context.textTheme.titleSmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (menuItem?.description != null &&
                      menuItem!.description!.isNotEmpty)
                    Text(
                      menuItem!.description!,
                      style: context.textTheme.bodySmall.withColor(
                        context.colors.textTertiary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  SizedBox(height: 8.w),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '৳${menuItem?.basePrice.toStringAsFixed(0) ?? '0'}',
                        style: context.textTheme.titleSmall.bold.withColor(
                          context.colors.primary,
                        ),
                      ),

                      if (menuItem != null)
                        BlocBuilder<CartBloc, CartState>(
                          builder: (context, state) {
                            final count =
                                state.cart?.quantityFor(menuItem!.id) ?? 0;

                            if (hasOptions && count > 0) {
                              return GestureDetector(
                                onTap: () => context.push(
                                  RoutePaths.itemDetails,
                                  extra: menuItem,
                                ),
                                child: CustomContainer(
                                  paddingHorizontal: 12.w,
                                  paddingVertical: 4.w,
                                  color: context.colors.primary,
                                  radiusAll: 20.r,
                                  child: Text(
                                    context.l10n.added(count),
                                    style: context
                                        .textTheme
                                        .labelMedium
                                        .semiBold
                                        .withColor(context.colors.white),
                                  ),
                                ),
                              );
                            }

                            return QuantityButton(
                              count: count,
                              onIncrement: () {
                                if (!widget.isRestaurantOpen) {
                                  ToastMessageHelper.show(
                                    context
                                        .l10n
                                        .thisRestaurantIsCurrentlyClosed,
                                  );
                                  return;
                                }
                                if (hasOptions && count == 0) {
                                  context.push(
                                    RoutePaths.itemDetails,
                                    extra: menuItem,
                                  );
                                  return;
                                }

                                final cartItem = state.cart?.items
                                    .where((i) => i.menuItemId == menuItem!.id)
                                    .firstOrNull;

                                if (cartItem != null) {
                                  context.read<CartBloc>().add(
                                    CartItemQuantityChanged(
                                      lineId: cartItem.lineId,
                                      quantity: cartItem.quantity + 1,
                                    ),
                                  );
                                } else {
                                  context.read<CartBloc>().add(
                                    CartItemAdded(
                                      AddCartItem(
                                        menuItemId: menuItem!.id,
                                        quantity: 1,
                                        mode: CartWriteMode.add,
                                      ),
                                    ),
                                  );
                                }
                                _fly();
                              },
                              onDecrement: () {
                                if (count > 0) {
                                  final cartItem = state.cart?.items
                                      .where(
                                        (i) => i.menuItemId == menuItem!.id,
                                      )
                                      .firstOrNull;
                                  if (cartItem != null) {
                                    context.read<CartBloc>().add(
                                      CartItemQuantityChanged(
                                        lineId: cartItem.lineId,
                                        quantity: cartItem.quantity - 1,
                                      ),
                                    );
                                  }
                                }
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
