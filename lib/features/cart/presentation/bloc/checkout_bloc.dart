import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_state.dart';
import 'package:cheering/features/orders/orders.dart';

/// Bill, checkout choices and order placement.
///
/// App-wide because the flow spans the checkout and placing-order screens;
/// every visit starts clean with [CheckoutStarted].
final class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._cart, this._orders) : super(const CheckoutState()) {
    on<CheckoutQueryChanged>(_onQueryChanged, transformer: restartable());
    on<CheckoutPaymentMethodChanged>(
      (event, emit) => emit(state.copyWith(paymentMethod: event.paymentMethod)),
    );
    on<CheckoutOrderSubmitted>(_onSubmitted, transformer: droppable());
  }

  final CartRepository _cart;
  final OrdersRepository _orders;

  Future<void> _onQueryChanged(
    CheckoutQueryChanged event,
    Emitter<CheckoutState> emit,
  ) async {
    final current = state.query;
    final CheckoutQuery query;
    switch (event) {
      case CheckoutStarted(:final addressId, :final promoCode):
        // A new checkout: forget the previous order and its bill.
        emit(const CheckoutState());
        query = CheckoutQuery(addressId: addressId, promoCode: promoCode);
      case CheckoutAddressChanged(:final addressId):
        query =
            current?.copyWith(addressId: addressId) ??
            CheckoutQuery(addressId: addressId);
      case CheckoutPromoCodeApplied(:final promoCode):
        if (current == null) return;
        query = current.copyWith(promoCode: promoCode);
      case CheckoutTipChanged(:final tip):
        if (current == null) return;
        query = current.copyWith(tip: tip);
      case CheckoutDeliveryTypeChanged(:final deliveryType):
        if (current == null) return;
        query = current.copyWith(deliveryType: deliveryType);
    }

    emit(state.copyWith(status: CheckoutStatus.loading, query: query));
    try {
      final summary = await _cart.checkoutSummary(query);
      emit(state.copyWith(status: CheckoutStatus.success, summary: summary));
    } catch (error) {
      emit(
        state.copyWith(
          status: CheckoutStatus.failure,
          loadFailure: AppException.from(error),
        ),
      );
    }
  }

  Future<void> _onSubmitted(
    CheckoutOrderSubmitted event,
    Emitter<CheckoutState> emit,
  ) async {
    final query = state.query;
    if (query == null || state.placedOrder != null) return;

    emit(state.copyWith(isPlacingOrder: true));
    try {
      final order = await _orders.place(
        NewOrder(
          paymentMethod: state.paymentMethod,
          addressId: query.addressId,
          promoCode: query.promoCode,
          tip: query.tip,
          deliveryType: query.deliveryType,
          specialInstructions: event.specialInstructions,
        ),
      );
      emit(
        state.copyWith(
          isPlacingOrder: false,
          placedOrder: PlacedOrder(
            orderId: order.id,
            displayNumber: order.orderNumber > 0
                ? '#${order.orderNumber}'
                : order.id,
            restaurantName: order.restaurantName.isEmpty
                ? null
                : order.restaurantName,
          ),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isPlacingOrder: false,
          placeFailure: AppException.from(error),
        ),
      );
    }
  }
}
