import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';

enum OrderTrackingStatus { initial, loading, success, failure }

@immutable
final class OrderTrackingState extends Equatable {
  const OrderTrackingState({
    this.status = OrderTrackingStatus.initial,
    this.tracking,
    this.failure,
  });

  final OrderTrackingStatus status;
  final OrderTracking? tracking;
  final AppException? failure;

  @override
  List<Object?> get props => [status, tracking, failure];
}
