import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/features/orders/orders_domain.dart';

/// Where an online payment stands. Only [paid] creates an order; every other
/// settled status means no money was taken and the cart is untouched.
enum PaymentStatus {
  /// Started; EPS has not confirmed it yet.
  initiated,
  paid,
  failed,
  cancelled,

  /// Not paid within 30 minutes.
  expired;

  /// No further change will come from the server.
  bool get isSettled => this != initiated;
}

/// An online (EPS) payment for the current cart.
@immutable
final class OnlinePayment extends Equatable {
  const OnlinePayment({
    required this.id,
    required this.status,
    this.amount = 0,
    this.redirectUrl,
    this.expiresAt,
    this.failureReason,
    this.financialEntity,
    this.order,
  });

  final String id;
  final PaymentStatus status;
  final double amount;

  /// EPS's payment page, opened in a WebView. Set when the payment starts.
  final String? redirectUrl;
  final DateTime? expiresAt;

  /// Why a [PaymentStatus.failed] payment was refused.
  final String? failureReason;

  /// How the customer paid, e.g. `BKash` or `VISA`.
  final String? financialEntity;

  /// The order created once the payment is [PaymentStatus.paid].
  final OrderDetail? order;

  @override
  List<Object?> get props => [
    id,
    status,
    amount,
    redirectUrl,
    expiresAt,
    failureReason,
    financialEntity,
    order,
  ];
}

/// The checkout choices an online payment is started with: the same as a
/// cash order, without a payment method.
@immutable
final class NewOnlinePayment extends Equatable {
  const NewOnlinePayment({
    required this.addressId,
    this.promoCode,
    this.tip,
    this.deliveryType,
    this.specialInstructions,
    this.scheduledFor,
  });

  final String addressId;
  final String? promoCode;
  final double? tip;
  final String? deliveryType;
  final String? specialInstructions;
  final DateTime? scheduledFor;

  @override
  List<Object?> get props => [
    addressId,
    promoCode,
    tip,
    deliveryType,
    specialInstructions,
    scheduledFor,
  ];
}
