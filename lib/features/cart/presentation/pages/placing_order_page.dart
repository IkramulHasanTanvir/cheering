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
import 'package:cheering/features/payments/payments.dart';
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

  /// Moves the online payment along: EPS's page, then the outcome.
  void _onPaymentStep(BuildContext context, CheckoutState state) {
    switch (state.paymentStep) {
      case OnlinePaymentStep.awaitingCustomer:
        unawaited(_openPaymentPage(state.onlinePayment?.redirectUrl));
      case OnlinePaymentStep.notPaid:
        final message =
            state.onlinePayment?.unpaidMessage(context.l10n) ??
            context.l10n.paymentFailed;
        ToastMessageHelper.show(message);
        // The cart is untouched: back to checkout to try again.
        context.pushReplacement(RoutePaths.checkout);
      case OnlinePaymentStep.stillPending:
        ToastMessageHelper.show(context.l10n.paymentPendingUpdateShortly);
        context.read<CartBloc>().add(const CartRequested());
        context.go(RoutePaths.ordersTab);
      case OnlinePaymentStep.none || OnlinePaymentStep.confirming:
        break;
    }
  }

  /// Shows EPS's page; however the customer leaves it, asks the server how
  /// the payment went.
  Future<void> _openPaymentPage(String? url) async {
    final checkout = context.read<CheckoutBloc>();
    if (url != null && url.isNotEmpty) {
      await context.push<void>(RoutePaths.epsPayment, extra: url);
    }
    checkout.add(const CheckoutPaymentReturned());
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
    final isConfirming =
        checkoutState.paymentStep == OnlinePaymentStep.confirming;
    final deliveryAddress =
        context.read<AddressBloc>().state.activeAddress?.formattedAddress ??
        context.l10n.deliveryAddress;

    return MultiBlocListener(
      listeners: [
        BlocListener<CheckoutBloc, CheckoutState>(
          listenWhen: (previous, current) =>
              previous.placedOrder != current.placedOrder,
          listener: (context, state) {
            final order = state.placedOrder;
            if (order == null) return;
            context.read<CartBloc>().add(const CartRequested());
            context.go(
              RoutePaths.orderPlaced,
              extra: OrderPlacedArgs(
                restaurantName:
                    order.restaurantName ??
                    cart?.restaurantName ??
                    context.l10n.restaurant,
                estimatedDeliveryMinutes:
                    state.summary?.estimatedDeliveryMinutes ?? 0,
                orderId: order.displayNumber,
                trackingOrderId: order.orderId,
              ),
            );
          },
        ),
        BlocListener<CheckoutBloc, CheckoutState>(
          listenWhen: (previous, current) =>
              previous.placeFailure != current.placeFailure,
          listener: (context, state) {
            if (state.placeFailure case final failure?) {
              ToastMessageHelper.show(failure.paymentLocalized(context.l10n));
            }
          },
        ),
        BlocListener<CheckoutBloc, CheckoutState>(
          listenWhen: (previous, current) =>
              previous.paymentStep != current.paymentStep,
          listener: _onPaymentStep,
        ),
      ],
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
            isConfirming
                ? context.l10n.confirmingPayment
                : context.l10n.placingYourOrder,
            style: context.textTheme.headlineSmall.semiBold,
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          const StripedProgressPainter(),
          SizedBox(height: 12.h),
          Text(
            isConfirming
                ? context.l10n.confirmingPaymentSubtitle
                : context.l10n.pleaseWaitAMomentWhile,
            style: context.textTheme.bodyMedium.withColor(
              context.colors.textTertiary,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 28.h),
          OrderDetailsCard(
            restaurantName: cart?.restaurantName ?? context.l10n.restaurant,
            deliveryAddress: deliveryAddress,
            items: cart?.items ?? const [],
            paymentMethod: checkoutState.paymentMethod,
          ),
          SizedBox(height: 28.h),
          CustomButton(
            text: checkoutState.isBusy
                ? context.l10n.placing
                : context.l10n.looksGood,
            isLoading: checkoutState.isBusy,
            onPressed: checkoutState.isBusy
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
                onPressed: checkoutState.isBusy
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
