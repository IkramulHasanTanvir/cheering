import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// Server-calculated bill for the current cart and checkout choices.
@immutable
final class CheckoutSummary extends Equatable {
  const CheckoutSummary({
    this.itemTotal = 0,
    this.deliveryFee = 0,
    this.deliveryDiscount = 0,
    this.deliveryType = DeliveryOption.standard,
    this.priorityFee = 0,
    this.platformFee = 0,
    this.discount = 0,
    this.tip = 0,
    this.grandTotal = 0,
    this.distanceKm = 0,
    this.estimatedDeliveryMinutes = 0,
    this.deliveryOptions = const [],
    this.freeDelivery,
    this.promoCode,
    this.promoError,
  });

  final double itemTotal;
  final double deliveryFee;
  final double deliveryDiscount;
  final String deliveryType;
  final double priorityFee;
  final double platformFee;
  final double discount;
  final double tip;
  final double grandTotal;
  final double distanceKm;
  final int estimatedDeliveryMinutes;
  final List<DeliveryOption> deliveryOptions;
  final FreeDelivery? freeDelivery;
  final String? promoCode;
  final String? promoError;

  @override
  List<Object?> get props => [
    itemTotal,
    deliveryFee,
    deliveryDiscount,
    deliveryType,
    priorityFee,
    platformFee,
    discount,
    tip,
    grandTotal,
    distanceKm,
    estimatedDeliveryMinutes,
    deliveryOptions,
    freeDelivery,
    promoCode,
    promoError,
  ];
}

/// A delivery speed the user can choose at checkout.
@immutable
final class DeliveryOption extends Equatable {
  const DeliveryOption({
    required this.type,
    required this.label,
    this.extraFee = 0,
    this.etaMinMinutes = 0,
    this.etaMaxMinutes = 0,
    this.isSelected = false,
  });

  static const String standard = 'STANDARD';

  final String type;
  final String label;
  final double extraFee;
  final int etaMinMinutes;
  final int etaMaxMinutes;
  final bool isSelected;

  @override
  List<Object?> get props => [
    type,
    label,
    extraFee,
    etaMinMinutes,
    etaMaxMinutes,
    isSelected,
  ];
}

/// A free-delivery offer and the order value that unlocks it.
@immutable
final class FreeDelivery extends Equatable {
  const FreeDelivery({
    required this.title,
    required this.minOrderAmount,
    this.endsAt,
  });

  final String title;
  final double minOrderAmount;
  final DateTime? endsAt;

  @override
  List<Object?> get props => [title, minOrderAmount, endsAt];
}
