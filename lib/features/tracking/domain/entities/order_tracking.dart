import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/shared/delivery/rider.dart';

/// Where an order is and what has happened to it so far.
@immutable
final class OrderTracking extends Equatable {
  const OrderTracking({
    required this.orderId,
    required this.status,
    this.timeline = const [],
    this.restaurantLatitude = 0,
    this.restaurantLongitude = 0,
    this.restaurantName = '',
    this.deliveryLatitude = 0,
    this.deliveryLongitude = 0,
    this.deliveryAddressText = '',
    this.estimatedDeliveryAt,
    this.etaMinutes,
    this.rider,
    this.riderLocation,
    this.liveTrackingAvailable = false,
  });

  final String orderId;
  final String status;
  final List<TrackingTimelineEntry> timeline;
  final double restaurantLatitude;
  final double restaurantLongitude;
  final String restaurantName;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final String deliveryAddressText;
  final DateTime? estimatedDeliveryAt;
  final int? etaMinutes;
  final Rider? rider;
  final RiderLocation? riderLocation;
  final bool liveTrackingAvailable;

  /// Nothing will change any more, so there is no need to keep refreshing.
  bool get isFinished => const {
    'DELIVERED',
    'CANCELLED',
    'REJECTED',
  }.contains(status.toUpperCase());

  @override
  List<Object?> get props => [
    orderId,
    status,
    timeline,
    restaurantLatitude,
    restaurantLongitude,
    restaurantName,
    deliveryLatitude,
    deliveryLongitude,
    deliveryAddressText,
    estimatedDeliveryAt,
    etaMinutes,
    rider,
    riderLocation,
    liveTrackingAvailable,
  ];
}

@immutable
final class RiderLocation extends Equatable {
  const RiderLocation({
    required this.latitude,
    required this.longitude,
    this.heading,
    this.speedKph,
    this.updatedAt,
  });

  final double latitude;
  final double longitude;
  final double? heading;
  final double? speedKph;
  final DateTime? updatedAt;

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    heading,
    speedKph,
    updatedAt,
  ];
}

@immutable
final class TrackingTimelineEntry extends Equatable {
  const TrackingTimelineEntry({
    required this.status,
    required this.at,
    this.note,
  });

  final String status;
  final DateTime at;
  final String? note;

  @override
  List<Object?> get props => [status, at, note];
}
