import 'dart:math' as math;

import 'package:cheering/core/helpers/map_marker_helper.dart';
import 'package:cheering/core/services/directions_api_client.dart';
import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:cheering/core/maps/map_location.dart';
import 'package:cheering/features/tracking/domain/entities/order_tracking.dart';
import 'package:cheering/features/tracking/presentation/helpers/tracking_status.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class TrackingMapOverlay {
  const TrackingMapOverlay({
    this.markers = const {},
    this.polylines = const {},
    this.routePoints = const [],
  });

  final Set<Marker> markers;
  final Set<Polyline> polylines;
  final List<LatLng> routePoints;

  static Future<TrackingMapOverlay> build({
    required OrderTracking tracking,
    required DirectionsApiClient directionsClient,
    required String riderLabel,
    required Color routeColor,
  }) async {
    final restaurant = TrackingMapGeometry.restaurantOf(tracking);
    final rider = TrackingMapGeometry.riderOf(tracking);
    final delivery = TrackingMapGeometry.deliveryOf(tracking);

    final icons = await Future.wait<BitmapDescriptor?>([
      if (delivery == null)
        Future<BitmapDescriptor?>.value()
      else
        _loadIcon(() => MapMarkerHelper.createLocationMarker(size: 58)),
      if (restaurant == null)
        Future<BitmapDescriptor?>.value()
      else
        _loadIcon(
          () => MapMarkerHelper.createSvgBadgeMarker(
            assetPath: Assets.icons.statusOrder.path,
          ),
        ),
      if (rider == null)
        Future<BitmapDescriptor?>.value()
      else
        _loadIcon(
          () => MapMarkerHelper.createProfileMarker(
            photoUrl: tracking.rider?.photoUrl,
            showOnlineDot: true,
            size: 34,
          ),
        ),
    ]);

    final customerIcon = icons[0];
    final restaurantIcon = icons[1];
    final riderIcon = icons[2];

    final client = directionsClient;

    final isOutForDelivery =
        TrackingStatus.normalize(tracking.status) ==
        TrackingStatus.outForDelivery;

    LatLng? origin;
    final LatLng? destination = delivery;
    List<LatLng>? waypoints;

    if (rider != null) {
      origin = rider;
      if (!isOutForDelivery && restaurant != null) {
        waypoints = [restaurant];
      }
    } else {
      origin = restaurant;
    }

    List<LatLng> points = const [];
    if (origin != null && destination != null) {
      points = await client.getRoute(
        origin: origin,
        destination: destination,
        waypoints: waypoints,
      );
    }

    if (points.isEmpty) {
      points = TrackingMapGeometry.routePointsOf(tracking);
    }

    return TrackingMapOverlay(
      routePoints: points,
      markers: {
        if (delivery != null && customerIcon != null)
          Marker(
            markerId: const MarkerId('customer'),
            position: delivery,
            icon: customerIcon,
            zIndexInt: 2,
            infoWindow: InfoWindow(title: tracking.deliveryAddressText),
          ),
        if (rider != null)
          Marker(
            markerId: const MarkerId('rider'),
            position: rider,
            icon:
                riderIcon ??
                BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure,
                ),
            zIndexInt: 3,
            infoWindow: InfoWindow(title: tracking.rider?.name ?? riderLabel),
          ),
        if (restaurant != null && restaurantIcon != null)
          Marker(
            markerId: const MarkerId('restaurant'),
            position: restaurant,
            icon: restaurantIcon,
            infoWindow: InfoWindow(title: tracking.restaurantName),
          ),
      },
      polylines: points.length < 2
          ? const {}
          : {
              Polyline(
                polylineId: const PolylineId('route'),
                color: routeColor,
                width: 5,
                points: points,
                startCap: Cap.roundCap,
                endCap: Cap.roundCap,
                jointType: JointType.round,
              ),
            },
    );
  }

  static Future<BitmapDescriptor?> _loadIcon(
    Future<BitmapDescriptor> Function() load,
  ) async {
    try {
      return await load();
    } catch (error, stackTrace) {
      debugPrint('Tracking marker failed: $error\n$stackTrace');
      return null;
    }
  }
}

abstract final class TrackingMapGeometry {
  static const initialZoom = 14.0;
  static const singlePointZoom = 15.0;
  static const boundsPadding = 72.0;

  static LatLng? restaurantOf(OrderTracking tracking) =>
      _validLatLng(tracking.restaurantLatitude, tracking.restaurantLongitude);

  static LatLng? riderOf(OrderTracking tracking) {
    final location = tracking.riderLocation;
    if (location == null) return null;
    return _validLatLng(location.latitude, location.longitude);
  }

  static LatLng? deliveryOf(OrderTracking tracking) =>
      _validLatLng(tracking.deliveryLatitude, tracking.deliveryLongitude);

  static List<LatLng> routePointsOf(OrderTracking tracking) {
    return [?restaurantOf(tracking), ?riderOf(tracking), ?deliveryOf(tracking)];
  }

  static LatLng initialTargetOf(OrderTracking tracking) =>
      riderOf(tracking) ??
      deliveryOf(tracking) ??
      restaurantOf(tracking) ??
      MapLocationDefaults.dhaka;

  static CameraUpdate? cameraUpdateOf(
    OrderTracking tracking, {
    List<LatLng>? routePoints,
  }) {
    final points = (routePoints != null && routePoints.isNotEmpty)
        ? routePoints
        : routePointsOf(tracking);
    if (points.isEmpty) return null;
    if (points.length == 1) {
      return CameraUpdate.newLatLngZoom(points.first, singlePointZoom);
    }
    return CameraUpdate.newLatLngBounds(_boundsOf(points), boundsPadding);
  }

  static LatLng? _validLatLng(double lat, double lng) {
    if (lat == 0 && lng == 0) return null;
    return LatLng(lat, lng);
  }

  static LatLngBounds _boundsOf(List<LatLng> points) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final point in points.skip(1)) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    if (minLat == maxLat) {
      minLat -= 0.01;
      maxLat += 0.01;
    }
    if (minLng == maxLng) {
      minLng -= 0.01;
      maxLng += 0.01;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}
