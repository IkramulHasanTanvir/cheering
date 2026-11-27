import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Which page of the order list, optionally filtered by status.
@immutable
final class OrdersQuery extends Equatable {
  const OrdersQuery({
    this.statusFilter,
    this.limit = 20,
    this.offset = 0,
    this.sort,
  });

  final String? statusFilter;
  final int limit;
  final int offset;
  final String? sort;

  @override
  List<Object?> get props => [statusFilter, limit, offset, sort];
}

/// The checkout choices an order is placed with.
@immutable
final class NewOrder extends Equatable {
  const NewOrder({
    required this.paymentMethod,
    required this.addressId,
    this.promoCode,
    this.tip,
    this.deliveryType,
    this.specialInstructions,
    this.scheduledFor,
  });

  final String paymentMethod;
  final String addressId;
  final String? promoCode;
  final double? tip;
  final String? deliveryType;
  final String? specialInstructions;
  final DateTime? scheduledFor;

  @override
  List<Object?> get props => [
    paymentMethod,
    addressId,
    promoCode,
    tip,
    deliveryType,
    specialInstructions,
    scheduledFor,
  ];
}

/// The customer's rating of a delivered order.
@immutable
final class OrderReview extends Equatable {
  const OrderReview({
    required this.orderId,
    required this.restaurantRating,
    this.riderRating,
    this.comment,
  });

  final String orderId;
  final int restaurantRating;
  final int? riderRating;
  final String? comment;

  @override
  List<Object?> get props => [orderId, restaurantRating, riderRating, comment];
}
