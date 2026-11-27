import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/features/food/food_domain.dart';

/// The user's cart. A cart holds items from one restaurant at a time.
@immutable
final class Cart extends Equatable {
  const Cart({
    this.id,
    this.restaurantId,
    this.restaurantName,
    this.restaurantIsOpen = false,
    this.items = const [],
    this.itemTotal = 0,
    this.itemCount = 0,
    this.minOrderAmount = 0,
    this.meetsMinimum = false,
    this.promotions = const [],
  });

  /// Null while the cart is empty.
  final String? id;
  final String? restaurantId;
  final String? restaurantName;
  final bool restaurantIsOpen;
  final List<CartItem> items;
  final double itemTotal;
  final int itemCount;
  final double minOrderAmount;
  final bool meetsMinimum;
  final List<Promotion> promotions;

  bool get isEmpty => items.isEmpty;

  /// Units of [menuItemId] across all of its configurations.
  int quantityFor(String menuItemId) => items
      .where((item) => item.menuItemId == menuItemId)
      .fold(0, (sum, item) => sum + item.quantity);

  /// The first cart line for [menuItemId], if any.
  CartItem? itemFor(String menuItemId) =>
      items.where((item) => item.menuItemId == menuItemId).firstOrNull;

  /// Units of one exact configuration (variant and add-ons).
  int quantityForConfiguration(
    String menuItemId,
    String? variantId,
    List<String> addOnIds,
  ) =>
      items
          .where((item) => item.matches(menuItemId, variantId, addOnIds))
          .firstOrNull
          ?.quantity ??
      0;

  /// A local preview of changing a line's quantity, shown while the server
  /// confirms. A quantity of zero or less removes the line.
  Cart withItemQuantity(String lineId, int quantity) {
    final updated = [
      for (final item in items)
        if (item.lineId != lineId)
          item
        else if (quantity > 0)
          item.withQuantity(quantity),
    ];
    return Cart(
      id: id,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      restaurantIsOpen: restaurantIsOpen,
      items: updated,
      itemTotal: updated.fold(0, (sum, item) => sum + item.lineTotal),
      itemCount: updated.fold(0, (sum, item) => sum + item.quantity),
      minOrderAmount: minOrderAmount,
      meetsMinimum: meetsMinimum,
      promotions: promotions,
    );
  }

  @override
  List<Object?> get props => [
    id,
    restaurantId,
    restaurantName,
    restaurantIsOpen,
    items,
    itemTotal,
    itemCount,
    minOrderAmount,
    meetsMinimum,
    promotions,
  ];
}

/// One line of the cart: a menu item in one configuration.
@immutable
final class CartItem extends Equatable {
  const CartItem({
    required this.lineId,
    required this.menuItemId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    this.imageUrl,
    this.variantId,
    this.variantName,
    this.addOnIds = const [],
    this.addOnNames = const [],
    this.addOns = const [],
    this.addOnsTotal = 0,
    this.lineTotal = 0,
    this.notes,
    this.isAvailable = true,
  });

  final String lineId;
  final String menuItemId;
  final String name;
  final String? imageUrl;
  final int quantity;
  final String? variantId;
  final String? variantName;
  final List<String> addOnIds;
  final List<String> addOnNames;
  final List<CartAddOn> addOns;
  final double unitPrice;
  final double addOnsTotal;
  final double lineTotal;
  final String? notes;
  final bool isAvailable;

  /// Whether this line is [menuItemId] with exactly this variant and add-ons
  /// (in any order).
  bool matches(String menuItemId, String? variantId, List<String> addOnIds) {
    if (this.menuItemId != menuItemId || this.variantId != variantId) {
      return false;
    }
    if (this.addOnIds.length != addOnIds.length) return false;
    final mine = [...this.addOnIds]..sort();
    final theirs = [...addOnIds]..sort();
    for (var i = 0; i < mine.length; i++) {
      if (mine[i] != theirs[i]) return false;
    }
    return true;
  }

  CartItem withQuantity(int quantity) {
    final addOnsPerUnit = this.quantity > 0 ? addOnsTotal / this.quantity : 0.0;
    return CartItem(
      lineId: lineId,
      menuItemId: menuItemId,
      name: name,
      imageUrl: imageUrl,
      quantity: quantity,
      variantId: variantId,
      variantName: variantName,
      addOnIds: addOnIds,
      addOnNames: addOnNames,
      addOns: addOns,
      unitPrice: unitPrice,
      addOnsTotal: addOnsPerUnit * quantity,
      lineTotal: (unitPrice + addOnsPerUnit) * quantity,
      notes: notes,
      isAvailable: isAvailable,
    );
  }

  @override
  List<Object?> get props => [
    lineId,
    menuItemId,
    name,
    imageUrl,
    quantity,
    variantId,
    variantName,
    addOnIds,
    addOnNames,
    addOns,
    unitPrice,
    addOnsTotal,
    lineTotal,
    notes,
    isAvailable,
  ];
}

/// An add-on chosen for a cart line.
@immutable
final class CartAddOn extends Equatable {
  const CartAddOn({
    required this.id,
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
  });

  final String id;
  final String name;
  final double unitPrice;
  final int quantity;

  @override
  List<Object?> get props => [id, name, unitPrice, quantity];
}
