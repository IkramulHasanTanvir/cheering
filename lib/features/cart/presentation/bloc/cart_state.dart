import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/cart/domain/entities/cart.dart';

enum CartStatus { initial, loading, success, failure }

@immutable
final class CartState extends Equatable {
  const CartState({
    this.status = CartStatus.initial,
    this.cart,
    this.pendingIds = const {},
    this.failure,
  });

  final CartStatus status;
  final Cart? cart;

  /// Menu item ids and line ids with a request in flight.
  final Set<String> pendingIds;

  /// The last error. Shown once as a toast by the app-wide cart listener.
  final AppException? failure;

  bool isItemUpdating(String id) => pendingIds.contains(id);

  CartState copyWith({
    CartStatus? status,
    Cart? cart,
    Set<String>? pendingIds,
    AppException? failure,
  }) => CartState(
    status: status ?? this.status,
    cart: cart ?? this.cart,
    pendingIds: pendingIds ?? this.pendingIds,
    failure: failure ?? this.failure,
  );

  @override
  List<Object?> get props => [status, cart, pendingIds, failure];
}
