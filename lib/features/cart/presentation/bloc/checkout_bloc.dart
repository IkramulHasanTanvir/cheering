import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_event.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_state.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/payments/payments.dart';

/// Bill, checkout choices and order placement.
///
/// Cash orders are placed directly. Online orders are paid first: the
/// payment is started, the customer pays on EPS's page, and the order exists
/// once the server confirms the money.
///
/// App-wide because the flow spans the checkout and placing-order screens;
/// every visit starts clean with [CheckoutStarted].
final class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc(this._cart, this._orders, this._payments)
    : super(const CheckoutState()) {
    on<CheckoutQueryChanged>(_onQueryChanged, transformer: restartable());
    on<CheckoutPaymentMethodChanged>(
      (event, emit) => emit(state.copyWith(paymentMethod: event.paymentMethod)),
    );
    on<CheckoutOrderSubmitted>(_onSubmitted, transformer: droppable());
    on<CheckoutPaymentReturned>(_onPaymentReturned, transformer: droppable());
  }

  final CartRepository _cart;
  final OrdersRepository _orders;
  final PaymentsRepository _payments;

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
    if (query == null || state.placedOrder != null || state.isBusy) return;

    emit(
      state.copyWith(isPlacingOrder: true, paymentStep: OnlinePaymentStep.none),
    );
    try {
      if (state.paysOnline) {
        final payment = await _payments.startEps(
          NewOnlinePayment(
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
            onlinePayment: payment,
            paymentStep: OnlinePaymentStep.awaitingCustomer,
          ),
        );
      } else {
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
          state.copyWith(isPlacingOrder: false, placedOrder: _placed(order)),
        );
      }
    } catch (error) {
      final failure = AppException.from(error);
      emit(
        state.copyWith(
          isPlacingOrder: false,
          placeFailure: failure,
          // Online payment is off for now: offer cash on delivery instead.
          paymentMethod: failure.isPaymentUnavailable
              ? PaymentMethods.cash
              : null,
        ),
      );
    }
  }

  Future<void> _onPaymentReturned(
    CheckoutPaymentReturned event,
    Emitter<CheckoutState> emit,
  ) async {
    final started = state.onlinePayment;
    if (started == null ||
        state.paymentStep != OnlinePaymentStep.awaitingCustomer) {
      return;
    }

    emit(state.copyWith(paymentStep: OnlinePaymentStep.confirming));
    try {
      await emit.forEach(
        _payments.confirm(started.id),
        onData: (payment) => state.copyWith(onlinePayment: payment),
      );
    } catch (_) {
      // No answer at all (e.g. offline). The server settles the payment on
      // its own and the app checks it again at the next start.
    }

    final payment = state.onlinePayment ?? started;
    switch (payment) {
      case OnlinePayment(status: PaymentStatus.paid, :final order?):
        emit(
          state.copyWith(
            placedOrder: _placed(order),
            paymentStep: OnlinePaymentStep.none,
          ),
        );
      case OnlinePayment(status: PaymentStatus.paid || PaymentStatus.initiated):
        emit(state.copyWith(paymentStep: OnlinePaymentStep.stillPending));
      case _:
        emit(state.copyWith(paymentStep: OnlinePaymentStep.notPaid));
    }
  }

  static PlacedOrder _placed(OrderDetail order) => PlacedOrder(
    orderId: order.id,
    displayNumber: order.orderNumber > 0 ? '#${order.orderNumber}' : order.id,
    restaurantName: order.restaurantName.isEmpty ? null : order.restaurantName,
  );
}
