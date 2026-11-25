import 'package:cheering/core/theme/app_text_theme.dart';
import 'dart:async';

import 'package:cheering/core/common_widgets/striped_progress_painter.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/features/cart/cart_routes.dart';
import 'package:cheering/core/router/route_paths.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_state.dart';
import 'package:cheering/features/cart/presentation/widgets/order_details_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class PlacingOrderPage extends StatefulWidget {
  const PlacingOrderPage({super.key});

  @override
  State<PlacingOrderPage> createState() => _PlacingOrderPageState();
}

class _PlacingOrderPageState extends State<PlacingOrderPage> {
  Timer? _timer;
  final _secondsLeft = ValueNotifier<int>(5);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft.value > 0) {
        _secondsLeft.value--;
      } else {
        timer.cancel();
        _placeOrder();
      }
    });
  }

  void _placeOrder() {
    context.read<CheckoutBloc>().add(const CheckoutOrderSubmitted());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _secondsLeft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.read<CartBloc>().state.cart;
    final checkoutState = context.watch<CheckoutBloc>().state;
    final deliveryAddress =
        context.read<AddressBloc>().state.activeAddress?.formattedAddress ??
        'Delivery Address';

    return BlocListener<CheckoutBloc, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.placedOrder != current.placedOrder ||
          previous.placeFailure != current.placeFailure,
      listener: (context, state) {
        if (state.placedOrder case final order?) {
          context.read<CartBloc>().add(const CartRequested());
          context.go(
            RoutePaths.orderPlaced,
            extra: OrderPlacedArgs(
              restaurantName:
                  order.restaurantName ?? cart?.restaurantName ?? 'Restaurant',
              estimatedDeliveryMinutes:
                  state.summary?.estimatedDeliveryMinutes ?? 0,
              orderId: order.displayNumber,
              trackingOrderId: order.orderId,
            ),
          );
        } else if (state.placeFailure case final failure?) {
          ToastMessageHelper.show(failure.message);
        }
      },
      child: SliverScaffold(
        sideContentPadding: 16.w,
        appBar: const CustomSliverAppBar(
          toolbarHeight: 0,
          expandedHeight: kToolbarHeight,
          flexibleChild: SizedBox.shrink(),
        ),
        bodyList: [
          Assets.images.placingOrder.image(width: 284.w, height: 176.w),
          SizedBox(height: 24.h),
          Text(
            context.l10n.placingYourOrder,
            style: context.textTheme.headlineSmall.semiBold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          const StripedProgressPainter(),
          SizedBox(height: 12.h),
          Text(
            context.l10n.pleaseWaitAMomentWhile,
            style: context.textTheme.bodyMedium.withColor(
              context.colors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 28.h),
          OrderDetailsCard(
            restaurantName: cart?.restaurantName ?? 'Restaurant',
            deliveryAddress: deliveryAddress,
            items: cart?.items ?? const [],
            paymentMethod: checkoutState.paymentMethod,
          ),
          SizedBox(height: 28.h),
          CustomButton(
            text: checkoutState.isPlacingOrder ? 'Placing...' : 'Looks Good',
            isLoading: checkoutState.isPlacingOrder,
            onPressed: checkoutState.isPlacingOrder
                ? null
                : () {
                    _timer?.cancel();
                    _placeOrder();
                  },
          ),
          SizedBox(height: 12.h),
          ValueListenableBuilder<int>(
            valueListenable: _secondsLeft,
            builder: (context, seconds, _) {
              return CustomButton(
                text: context.l10n.modifyCountdown(seconds),
                backgroundColor: Colors.transparent,
                textColor: context.colors.textPrimary,
                bordersColor: context.colors.borderPrimary,
                onPressed: checkoutState.isPlacingOrder
                    ? null
                    : () {
                        _timer?.cancel();
                        context.pop();
                      },
              );
            },
          ),
          SizedBox(height: 100.h),
        ],
      ),
    );
  }
}
