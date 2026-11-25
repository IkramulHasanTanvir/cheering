import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';

sealed class CartEvent {
  const CartEvent();
}

/// The cart should be (re)loaded.
final class CartRequested extends CartEvent {
  const CartRequested();
}

/// The session ended; forget the previous user's cart.
final class CartCleared extends CartEvent {
  const CartCleared();
}

/// A change to the cart. All mutations run one after another, in order.
sealed class CartMutation extends CartEvent {
  const CartMutation();

  /// The id shown as "updating" in the UI while this mutation runs.
  String get pendingId;
}

final class CartItemAdded extends CartMutation {
  const CartItemAdded(this.item);

  final AddCartItem item;

  @override
  String get pendingId => item.menuItemId;
}

/// A line's quantity changed. Zero or less removes the line.
final class CartItemQuantityChanged extends CartMutation {
  const CartItemQuantityChanged({
    required this.lineId,
    required this.quantity,
    this.notes,
  });

  final String lineId;
  final int quantity;
  final String? notes;

  @override
  String get pendingId => lineId;
}

final class CartAddOnQuantityChanged extends CartMutation {
  const CartAddOnQuantityChanged({
    required this.item,
    required this.addOnId,
    required this.quantity,
  });

  final CartItem item;
  final String addOnId;
  final int quantity;

  @override
  String get pendingId => item.lineId;
}

final class CartItemRemoved extends CartMutation {
  const CartItemRemoved(this.lineId);

  final String lineId;

  @override
  String get pendingId => lineId;
}
