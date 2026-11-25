import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';

enum CheckoutStatus { initial, loading, success, failure }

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
    this.paymentMethod = 'COD',
    this.loadFailure,
    this.isPlacingOrder = false,
    this.placedOrder,
    this.placeFailure,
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

  CheckoutState copyWith({
    CheckoutStatus? status,
    CheckoutQuery? query,
    CheckoutSummary? summary,
    String? paymentMethod,
    AppException? loadFailure,
    bool? isPlacingOrder,
    PlacedOrder? placedOrder,
    AppException? placeFailure,
  }) => CheckoutState(
    status: status ?? this.status,
    query: query ?? this.query,
    summary: summary ?? this.summary,
    paymentMethod: paymentMethod ?? this.paymentMethod,
    loadFailure: loadFailure ?? this.loadFailure,
    isPlacingOrder: isPlacingOrder ?? this.isPlacingOrder,
    placedOrder: placedOrder ?? this.placedOrder,
    placeFailure: placeFailure ?? this.placeFailure,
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
  ];
}
