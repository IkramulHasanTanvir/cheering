import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary_params.dart';
import 'package:cheering/features/cart/presentation/blocs/checkout_summary/checkout_summary_bloc.dart';
import 'package:cheering/features/cart/presentation/blocs/checkout_summary/checkout_summary_event.dart';
import 'package:cheering/features/cart/presentation/blocs/checkout_summary/checkout_summary_state.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/bill_details_card.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/cart_botton_bar_widget.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/cart_item_container.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/cart_loading_shimmer.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/delivery_mode_toggle_widget.dart';
import 'package:cheering/features/cart/presentation/screens/widgets/promo_code_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/features/cart/presentation/blocs/cart/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/blocs/cart/cart_event.dart';
import 'package:cheering/features/cart/presentation/blocs/cart/cart_state.dart';
import 'package:cheering/features/address/domain/entities/address_entity.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  int selectedIndex = 0;

  void _applyPromoCode(String code) {
    final addressId = context.read<AddressBloc>().state.activeDefaultId;
    if (addressId != null) {
      context.read<CheckoutSummaryBloc>().add(
        LoadCheckoutSummary(
          CheckoutSummaryParams(addressId: addressId, promoCode: code),
        ),
      );
    }
  }

  /// Orders need a saved address (the API takes an `address_id`), so the GPS
  /// location is saved first — the same add-address flow the address screen
  /// uses. The new address becomes the selected one, then checkout opens.
  Future<void> _saveCurrentLocationThenCheckout(AddressEntity current) async {
    final saved = await context.push<bool>(
      RoutePaths.addAddress,
      extra: current.copyWith(id: '', type: AddressType.home, isDefault: false),
    );
    if (saved == true && mounted) context.push(RoutePaths.checkout);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.cart != current.cart ||
          previous.errorMessage != current.errorMessage,
      builder: (context, state) {
        final checkoutError = switch (state.cart) {
          final cart? when !cart.restaurantIsOpen =>
            'Restaurant is currently closed',
          final cart? when cart.items.any((item) => !item.isAvailable) =>
            'Remove unavailable items to continue',
          _ => null,
        };

        return SliverScaffold(
          isNavWrap: false,
          backgroundColor: context.colors.bgSecondary,
          appBar: CustomSliverAppBar(
            backgroundColor: context.colors.bgSecondary,
            title: 'Your cart',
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
                          'Pickup mode is not available yet');
                  },
                ),
              ),
            ),
          ),
          bottomNavigationBar:
              state.cart?.items != null && state.cart!.items.isNotEmpty
              ? CartBottomBarWidget(
                  errorText: checkoutError,
                  onPressed: checkoutError != null
                      ? null
                      : () {
                          final addressState = context.read<AddressBloc>().state;
                          final activeAddress = addressState.activeAddress;
                          final hasGpsFix = activeAddress != null &&
                              activeAddress.latitude != 0 &&
                              activeAddress.longitude != 0;
                          if (activeAddress == null ||
                              (activeAddress.isCurrentLocation && !hasGpsFix)) {
                            context.push(RoutePaths.address);
                          } else if (activeAddress.isCurrentLocation) {
                            _saveCurrentLocationThenCheckout(activeAddress);
                          } else {
                            final checkoutBloc = context.read<CheckoutSummaryBloc>();
                            final activeCode = checkoutBloc.state.currentParams?.promoCode ??
                                checkoutBloc.state.summary?.promoCode;
                            final isValid = activeCode != null &&
                                state.cart!.promotions.any((p) => p.code == activeCode);
                            if (activeCode != null && !isValid) {
                              final addressId = addressState.activeDefaultId ?? activeAddress.id;
                              checkoutBloc.add(
                                LoadCheckoutSummary(CheckoutSummaryParams(addressId: addressId)),
                              );
                            }
                            context.push(RoutePaths.checkout);
                          }
                        },
                  totalPrice: state.cart!.itemTotal)
              : const SizedBox.shrink(),
          bodyList: switch (state.status) {
            CartStatus.initial ||
            CartStatus.loading => [const CartLoadingShimmer()],
            CartStatus.failure => [
              EmptyState(
                icon: Assets.images.cartEmpty.image(width: 76.w, height: 76.w),
                  message: state.errorMessage ?? 'Something went wrong'),
            ],
            CartStatus.success
                when state.cart == null || state.cart!.items.isEmpty =>
              [ EmptyState(
                icon: Assets.images.cartEmpty.image(width: 76.w, height: 76.w),
                  message: 'Your cart is empty',
                  subMessage: 'Looks like you haven\'t added anything yet.\nExplore restaurants to get started.',
                  onPressed: () {
                    context.go(RoutePaths.foodTab);
                  },
              )
              ],
            CartStatus.success => [
              SizedBox(height: 16.w),
              CartItemContainer(
                cart: state.cart!,
                onUpdateItem: (params) {
                  context.read<CartBloc>().add(
                    AddOrUpdateCartItemEvent(params),
                  );
                },
              ),
              SizedBox(height: 20.w),
              BlocBuilder<CheckoutSummaryBloc, CheckoutSummaryState>(
                builder: (context, checkoutState) {
                  final activeCode = checkoutState.summary?.promoCode ??
                      checkoutState.currentParams?.promoCode;
                  final isValid = state.cart!.promotions
                      .any((p) => p.code == activeCode);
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
