import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_state.dart';
import 'package:cheering/features/cart/presentation/widgets/bill_details_card.dart';
import 'package:cheering/features/cart/presentation/widgets/cart_bottom_bar_widget.dart';
import 'package:cheering/features/cart/presentation/widgets/cart_item_container.dart';
import 'package:cheering/features/cart/presentation/widgets/cart_loading_shimmer.dart';
import 'package:cheering/features/cart/presentation/widgets/delivery_mode_toggle_widget.dart';
import 'package:cheering/features/cart/presentation/widgets/promo_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_event.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_state.dart';
import 'package:cheering/features/address/address.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    context.read<CartBloc>().add(const CartRequested());
  }

  /// Prices the cart with [code] so the promo card can show whether it applies.
  void _applyPromoCode(String code) {
    final addressId = context.read<AddressBloc>().state.activeDefaultId;
    if (addressId != null) {
      context.read<CheckoutBloc>().add(
        CheckoutStarted(addressId, promoCode: code),
      );
    }
  }

  /// Starts a fresh checkout, keeping the chosen promo only if it applies.
  void _goToCheckout(Cart cart) {
    final addressState = context.read<AddressBloc>().state;
    final address = addressState.activeAddress;
    if (address == null || address.isCurrentLocation) {
      context.push(RoutePaths.address);
      return;
    }
    final checkout = context.read<CheckoutBloc>().state;
    final code = checkout.query?.promoCode ?? checkout.summary?.promoCode;
    final applies = cart.promotions.any((p) => p.code == code);
    context.read<CheckoutBloc>().add(
      CheckoutStarted(
        addressState.activeDefaultId ?? address.id,
        promoCode: applies ? code : null,
      ),
    );
    context.push(RoutePaths.checkout);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.cart != current.cart ||
          previous.failure != current.failure,
      builder: (context, state) {
        return SliverScaffold(
          isNavWrap: false,
          backgroundColor: context.colors.bgSecondary,
          appBar: CustomSliverAppBar(
            backgroundColor: context.colors.bgSecondary,
            title: context.l10n.yourCart,
            flexibleChild: const SizedBox.shrink(),
            expandedHeight: 110.w,
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(40.w),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: 8.0.w,
                  horizontal: 16.w,
                ),
                child: DeliveryModeToggleWidget(
                  selectedIndex: selectedIndex,
                  onChanged: (int value) {
                    ToastMessageHelper.show(
                      context.l10n.pickupModeIsNotAvailable,
                    );
                  },
                ),
              ),
            ),
          ),
          bottomNavigationBar:
              state.cart?.items != null && state.cart!.items.isNotEmpty
              ? CartBottomBarWidget(
                  errorText: state.cart?.restaurantIsOpen == false
                      ? context.l10n.restaurantIsCurrentlyClosed
                      : null,
                  onPressed: state.cart?.restaurantIsOpen == false
                      ? null
                      : () => _goToCheckout(state.cart!),
                  totalPrice: state.cart!.itemTotal,
                )
              : const SizedBox.shrink(),
          bodyList: switch (state.status) {
            CartStatus.initial ||
            CartStatus.loading => [const CartLoadingShimmer()],
            CartStatus.failure => [
              EmptyState(
                icon: Assets.images.cartEmpty.image(width: 76.w, height: 76.w),
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],
            CartStatus.success
                when state.cart == null || state.cart!.items.isEmpty =>
              [
                EmptyState(
                  icon: Assets.images.cartEmpty.image(
                    width: 76.w,
                    height: 76.w,
                  ),
                  message: context.l10n.yourCartIsEmpty,
                  subMessage: context.l10n.looksLikeYouHavenT,
                  onPressed: () {
                    context.go(RoutePaths.foodTab);
                  },
                ),
              ],
            CartStatus.success => [
              SizedBox(height: 16.w),
              CartItemContainer(
                cart: state.cart!,
                onUpdateItem: (params) {
                  context.read<CartBloc>().add(CartItemAdded(params));
                },
              ),
              SizedBox(height: 20.w),
              BlocBuilder<CheckoutBloc, CheckoutState>(
                builder: (context, checkoutState) {
                  final activeCode =
                      checkoutState.summary?.promoCode ??
                      checkoutState.query?.promoCode;
                  final isValid = state.cart!.promotions.any(
                    (p) => p.code == activeCode,
                  );
                  return PromoCodeCard(
                    promotions: state.cart!.promotions,
                    itemTotal: state.cart!.itemTotal,
                    selectedCode: isValid ? activeCode : null,
                    onSelected: _applyPromoCode,
                  );
                },
              ),
              SizedBox(height: 24.w),
              BillDetailsCard(
                itemTotal: state.cart!.itemTotal,
                itemCount: state.cart!.itemCount,
                minOrderAmount: state.cart!.minOrderAmount,
              ),
              SizedBox(height: 204.w),
            ],
          },
        );
      },
    );
  }
}
