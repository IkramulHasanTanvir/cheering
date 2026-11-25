import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';
import 'package:cheering/features/orders/domain/entities/order_requests.dart';

enum OrderListStatus { initial, loading, success, failure }

@immutable
final class OrderListState extends Equatable {
  const OrderListState({
    this.status = OrderListStatus.initial,
    this.orders = const [],
    this.query = const OrdersQuery(),
    this.failure,
  });

  final OrderListStatus status;
  final List<Order> orders;

  /// The query the current [orders] belong to (selected tab).
  final OrdersQuery query;
  final AppException? failure;

  @override
  List<Object?> get props => [status, orders, query, failure];
}
