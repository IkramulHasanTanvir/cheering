import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';
import 'package:cheering/features/cart/domain/entities/cart_requests.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_event.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_state.dart';

/// App-wide cart, shared by menus, item details, the cart and checkout.
final class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc(this._repository) : super(const CartState()) {
    on<CartRequested>(_onRequested, transformer: restartable());
    on<CartCleared>((event, emit) => emit(const CartState()));
    // One queue for every kind of change, so taps are applied in order and a
    // rollback can never overwrite a later change.
    on<CartMutation>(_onMutation, transformer: sequential());
  }

  final CartRepository _repository;

  Future<void> _onRequested(
    CartRequested event,
    Emitter<CartState> emit,
  ) async {
    if (state.cart == null) emit(state.copyWith(status: CartStatus.loading));

    await emit.forEach<Cart>(
      _repository.watchCart(),
      onData: (cart) => state.copyWith(status: CartStatus.success, cart: cart),
      onError: (error, _) => state.copyWith(
        status: state.cart == null ? CartStatus.failure : null,
        failure: AppException.from(error),
      ),
    );
  }

  Future<void> _onMutation(CartMutation event, Emitter<CartState> emit) async {
    final before = state.cart;
    final id = event.pendingId;

    emit(
      state.copyWith(
        pendingIds: {...state.pendingIds, id},
        // Quantity changes show instantly; the server confirms below.
        cart: switch (event) {
          CartItemQuantityChanged(:final lineId, :final quantity) =>
            before?.withItemQuantity(lineId, quantity),
          _ => null,
        },
      ),
    );

    try {
      final cart = await switch (event) {
        CartItemAdded(:final item) => _repository.addItem(item),
        CartItemQuantityChanged(:final lineId, :final quantity, :final notes) =>
          _repository.setItemQuantity(lineId, quantity, notes: notes),
        CartAddOnQuantityChanged() => _repository.addItem(_withAddOn(event)),
        CartItemRemoved(:final lineId) => _repository.removeItem(lineId),
      };
      emit(
        state.copyWith(
          status: CartStatus.success,
          cart: cart,
          pendingIds: {...state.pendingIds}..remove(id),
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          cart: before,
          pendingIds: {...state.pendingIds}..remove(id),
          failure: AppException.from(error),
        ),
      );
    }
  }

  /// The line re-sent with one add-on's quantity changed (zero removes it).
  static AddCartItem _withAddOn(CartAddOnQuantityChanged event) {
    final item = event.item;
    return AddCartItem(
      menuItemId: item.menuItemId,
      variantId: item.variantId,
      quantity: item.quantity,
      mode: CartWriteMode.set,
      notes: item.notes,
      addOns: [
        for (final addOn in item.addOns)
          if (addOn.id != event.addOnId)
            AddOnSelection(addOnId: addOn.id, quantity: addOn.quantity)
          else if (event.quantity > 0)
            AddOnSelection(addOnId: addOn.id, quantity: event.quantity),
      ],
    );
  }
}
