import 'package:meta/meta.dart';

/// A point on Earth, in degrees.
@immutable
final class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);

  @override
  String toString() => 'GeoPoint($latitude, $longitude)';
}

/// Where the user wants things delivered right now.
///
/// Features that rank or price by distance (food, search) read this; the
/// address feature provides it. Neither depends on the other.
abstract interface class DeliveryLocation {
  /// `null` until the user has a usable address or location.
  GeoPoint? get point;
}
