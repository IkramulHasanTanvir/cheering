import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';
import 'package:cheering/features/payments/payments.dart';

enum CheckoutStatus { initial, loading, success, failure }

/// Where an online payment of this checkout stands.
enum OnlinePaymentStep {
  /// No online payment, or the last one is done with.
  none,

  /// Started: the customer is to pay on EPS's page.
  awaitingCustomer,

  /// Back from EPS's page; asking the server whether it was paid.
  confirming,

  /// Ended without an order (failed, cancelled or expired). Back to
  /// checkout; the cart is untouched.
  notPaid,

  /// EPS has not confirmed in time. The server keeps checking and creates
  /// the order later.
  stillPending,
}

/// The order created by a successful checkout.
@immutable
final class PlacedOrder extends Equatable {
  const PlacedOrder({
    required this.orderId,
    required this.displayNumber,
    this.restaurantName,
  });

  /// Server id, used to open tracking.
  final String orderId;

  /// What the customer sees, e.g. `#1042`.
  final String displayNumber;
  final String? restaurantName;

  @override
  List<Object?> get props => [orderId, displayNumber, restaurantName];
}

@immutable
final class CheckoutState extends Equatable {
  const CheckoutState({
    this.status = CheckoutStatus.initial,
    this.query,
    this.summary,
    this.paymentMethod = PaymentMethods.cash,
    this.loadFailure,
    this.isPlacingOrder = false,
    this.placedOrder,
    this.placeFailure,
    this.onlinePayment,
    this.paymentStep = OnlinePaymentStep.none,
  });

  final CheckoutStatus status;

  /// The choices the current [summary] was calculated for.
  final CheckoutQuery? query;
  final CheckoutSummary? summary;
  final String paymentMethod;
  final AppException? loadFailure;
  final bool isPlacingOrder;
  final PlacedOrder? placedOrder;

  /// The last failed order attempt. Shown once as a toast.
  final AppException? placeFailure;

  /// The online payment of this checkout, as last reported by the server.
  final OnlinePayment? onlinePayment;
  final OnlinePaymentStep paymentStep;

  bool get paysOnline => paymentMethod == PaymentMethods.online;

  /// An order is being placed or paid for; checkout choices are locked.
  bool get isBusy =>
      isPlacingOrder ||
      paymentStep == OnlinePaymentStep.awaitingCustomer ||
      paymentStep == OnlinePaymentStep.confirming;

  CheckoutState copyWith({
    CheckoutStatus? status,
    CheckoutQuery? query,
    CheckoutSummary? summary,
    String? paymentMethod,
    AppException? loadFailure,
    bool? isPlacingOrder,
    PlacedOrder? placedOrder,
    AppException? placeFailure,
    OnlinePayment? onlinePayment,
    OnlinePaymentStep? paymentStep,
  }) => CheckoutState(
    status: status ?? this.status,
    query: query ?? this.query,
    summary: summary ?? this.summary,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    loadFailure: loadFailure ?? this.loadFailure,
    isPlacingOrder: isPlacingOrder ?? this.isPlacingOrder,
    placedOrder: placedOrder ?? this.placedOrder,
    placeFailure: placeFailure ?? this.placeFailure,
    onlinePayment: onlinePayment ?? this.onlinePayment,
    paymentStep: paymentStep ?? this.paymentStep,
  );

  @override
  List<Object?> get props => [
    status,
    query,
    summary,
    paymentMethod,
    loadFailure,
    isPlacingOrder,
    placedOrder,
    placeFailure,
    onlinePayment,
    paymentStep,
  ];
}
