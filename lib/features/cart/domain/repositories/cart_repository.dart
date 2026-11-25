import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/entities/checkout_summary.dart';

/// The server-side cart. Every mutation returns the updated cart.
abstract interface class CartRepository {
  /// Cached cart first, then the server's when it changed.
  Stream<Cart> watchCart();

  Future<Cart> addItem(AddCartItem item);

  /// Sets a line's quantity; zero or less removes the line.
  Future<Cart> setItemQuantity(String lineId, int quantity, {String? notes});

  Future<Cart> removeItem(String lineId);

  Future<CheckoutSummary> checkoutSummary(CheckoutQuery query);
}
