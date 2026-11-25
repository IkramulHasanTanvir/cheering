import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';
import 'package:cheering/shared/delivery/rider.dart';

/// JSON mapping for the order tracking API.
abstract final class TrackingCodecs {
  static const tracking = JsonCodec<OrderTracking>(
    decode: _tracking,
    encode: _trackingJson,
  );

  static OrderTracking _tracking(Map<String, dynamic> json) {
    final location = json.object('rider_location');
    return OrderTracking(
      orderId: json.string('order_id'),
      status: json.string('status', 'PENDING'),
      // An entry without a valid time cannot be placed on the timeline.
      timeline: [
        for (final entry in json.list('timeline', (e) => e))
          if (entry.date('at') case final at?)
            TrackingTimelineEntry(
              status: entry.string('status'),
              at: at.toLocal(),
              note: entry.stringOrNull('note'),
            ),
      ],
      restaurantLatitude: json.number('restaurant_latitude'),
      restaurantLongitude: json.number('restaurant_longitude'),
      restaurantName: json.string('restaurant_name'),
      deliveryLatitude: json.number('delivery_latitude'),
      deliveryLongitude: json.number('delivery_longitude'),
      deliveryAddressText: json.string('delivery_address_text'),
      estimatedDeliveryAt: json.date('estimated_delivery_at')?.toLocal(),
      etaMinutes: json.numberOrNull('eta_minutes')?.toInt(),
      rider: switch (json.object('rider')) {
        final rider? => Rider.codec.decode(rider),
        null => null,
      },
      riderLocation: location == null
          ? null
          : RiderLocation(
              latitude: location.number('latitude'),
              longitude: location.number('longitude'),
              heading: location.numberOrNull('heading'),
              speedKph: location.numberOrNull('speed_kph'),
              updatedAt: location.date('updated_at')?.toLocal(),
            ),
      liveTrackingAvailable: json.flag('live_tracking_available'),
    );
  }

  static String? _time(DateTime? value) => value?.toUtc().toIso8601String();

  static Map<String, dynamic> _trackingJson(OrderTracking t) => {
    'order_id': t.orderId,
    'status': t.status,
    'timeline': [
      for (final e in t.timeline)
        {'status': e.status, 'at': _time(e.at), 'note': e.note},
    ],
    'restaurant_latitude': t.restaurantLatitude,
    'restaurant_longitude': t.restaurantLongitude,
    'restaurant_name': t.restaurantName,
    'delivery_latitude': t.deliveryLatitude,
    'delivery_longitude': t.deliveryLongitude,
    'delivery_address_text': t.deliveryAddressText,
    'estimated_delivery_at': _time(t.estimatedDeliveryAt),
    'eta_minutes': t.etaMinutes,
    if (t.rider case final rider?) 'rider': Rider.codec.encode(rider),
    if (t.riderLocation case final l?)
      'rider_location': {
        'latitude': l.latitude,
        'longitude': l.longitude,
        'heading': l.heading,
        'speed_kph': l.speedKph,
        'updated_at': _time(l.updatedAt),
      },
    'live_tracking_available': t.liveTrackingAvailable,
  };
}
