import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/orders/domain/entities/order.dart';

enum OrderDetailsStatus { initial, loading, success, failure }

@immutable
final class OrderDetailsState extends Equatable {
  const OrderDetailsState({
    this.status = OrderDetailsStatus.initial,
    this.order,
    this.failure,
    this.isCancelling = false,
    this.isCancelSuccess = false,
    this.cancelFailure,
  });

  final OrderDetailsStatus status;
  final OrderDetail? order;
  final AppException? failure;
  final bool isCancelling;
  final bool isCancelSuccess;
  final AppException? cancelFailure;

  OrderDetailsState copyWith({
    OrderDetailsStatus? status,
    OrderDetail? order,
    AppException? failure,
    bool? isCancelling,
    bool? isCancelSuccess,
    AppException? cancelFailure,
  }) => OrderDetailsState(
    status: status ?? this.status,
    order: order ?? this.order,
    failure: failure ?? this.failure,
    isCancelling: isCancelling ?? this.isCancelling,
    isCancelSuccess: isCancelSuccess ?? this.isCancelSuccess,
    cancelFailure: cancelFailure ?? this.cancelFailure,
  );

  @override
  List<Object?> get props => [
    status,
    order,
    failure,
    isCancelling,
    isCancelSuccess,
    cancelFailure,
  ];
}
