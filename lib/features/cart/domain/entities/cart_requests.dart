import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';

/// How the server combines an [AddCartItem] with an existing line.
enum CartWriteMode {
  /// Add [AddCartItem.quantity] to the existing line.
  add,

  /// Replace the line's quantity with [AddCartItem.quantity].
  set,
}

/// A request to put a menu item into the cart.
@immutable
final class AddCartItem extends Equatable {
  const AddCartItem({
    required this.menuItemId,
    required this.quantity,
    this.variantId,
    this.addOnIds = const [],
    this.addOns,
    this.mode,
    this.notes,
  });

  final String menuItemId;
  final int quantity;
  final String? variantId;

  /// Add-ons with a quantity of one each. Ignored when [addOns] is given.
  final List<String> addOnIds;

  /// Add-ons with explicit quantities.
  final List<AddOnSelection>? addOns;

  /// `null` keeps the server's default behaviour.
  final CartWriteMode? mode;
  final String? notes;

  @override
  List<Object?> get props => [
    menuItemId,
    quantity,
    variantId,
    addOnIds,
    addOns,
    mode,
    notes,
  ];
}

@immutable
final class AddOnSelection extends Equatable {
  const AddOnSelection({required this.addOnId, this.quantity = 1});

  final String addOnId;
  final int quantity;

  @override
  List<Object?> get props => [addOnId, quantity];
}

/// The checkout choices the bill is calculated for.
@immutable
final class CheckoutQuery extends Equatable {
  const CheckoutQuery({
    required this.addressId,
    this.promoCode,
    this.tip = 0,
    this.deliveryType = DeliveryOption.standard,
  });

  final String addressId;
  final String? promoCode;
  final double tip;
  final String deliveryType;

  CheckoutQuery copyWith({
    String? addressId,
    String? promoCode,
    double? tip,
    String? deliveryType,
  }) => CheckoutQuery(
    addressId: addressId ?? this.addressId,
    promoCode: promoCode ?? this.promoCode,
    tip: tip ?? this.tip,
    deliveryType: deliveryType ?? this.deliveryType,
  );

  @override
  List<Object?> get props => [addressId, promoCode, tip, deliveryType];
}
