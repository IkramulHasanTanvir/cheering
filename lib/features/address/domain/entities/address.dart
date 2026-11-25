import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'package:cheering/shared/location/delivery_location.dart';

enum AddressType { home, work, other, unknown }

/// A delivery address: one saved on the server, or the device's current
/// location (see [currentLocationId]).
@immutable
final class Address extends Equatable {
  const Address({
    required this.id,
    required this.latitude,
    required this.longitude,
    this.type = AddressType.other,
    this.label,
    this.streetAddress,
    this.apartment,
    this.landmark,
    this.city,
    this.postalCode,
    this.contactPhone,
    this.isDefault = false,
  });

  /// Id of the GPS-derived row, which only ever exists on the device.
  static const String currentLocationId = 'current_location';

  final String id;
  final AddressType type;
  final String? label;
  final String? streetAddress;
  final String? apartment;
  final String? landmark;
  final String? city;
  final String? postalCode;
  final String? contactPhone;
  final double latitude;
  final double longitude;
  final bool isDefault;

  bool get isCurrentLocation => id == currentLocationId;

  GeoPoint get point => GeoPoint(latitude, longitude);

  /// False for the placeholder shown before a location is known.
  bool get hasLocation => latitude != 0 || longitude != 0;

  /// Apartment, street, landmark and city, without repeating the city.
  String get formattedAddress {
    final parts = [
      for (final part in [apartment, streetAddress, landmark])
        if (part != null && part.isNotEmpty) part,
    ];
    final city = this.city;
    if (city != null && city.isNotEmpty) {
      final lower = city.toLowerCase();
      if (!parts.any((p) => p.toLowerCase().contains(lower))) parts.add(city);
    }
    return parts.isNotEmpty ? parts.join(', ') : (label ?? '');
  }

  Address copyWith({
    String? id,
    AddressType? type,
    String? label,
    String? streetAddress,
    String? apartment,
    String? landmark,
    String? city,
    String? postalCode,
    String? contactPhone,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) => Address(
    id: id ?? this.id,
    type: type ?? this.type,
    label: label ?? this.label,
    streetAddress: streetAddress ?? this.streetAddress,
    apartment: apartment ?? this.apartment,
    landmark: landmark ?? this.landmark,
    city: city ?? this.city,
    postalCode: postalCode ?? this.postalCode,
    contactPhone: contactPhone ?? this.contactPhone,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  List<Object?> get props => [
    id,
    type,
    label,
    streetAddress,
    apartment,
    landmark,
    city,
    postalCode,
    contactPhone,
    latitude,
    longitude,
    isDefault,
  ];
}

/// The fields of an address the user is creating or editing.
@immutable
final class AddressDraft extends Equatable {
  const AddressDraft({
    required this.type,
    required this.latitude,
    required this.longitude,
    this.label,
    this.streetAddress,
    this.apartment,
    this.landmark,
    this.city,
    this.postalCode,
    this.contactPhone,
  });

  final AddressType type;
  final String? label;
  final String? streetAddress;
  final String? apartment;
  final String? landmark;
  final String? city;
  final String? postalCode;
  final String? contactPhone;
  final double latitude;
  final double longitude;

  @override
  List<Object?> get props => [
    type,
    label,
    streetAddress,
    apartment,
    landmark,
    city,
    postalCode,
    contactPhone,
    latitude,
    longitude,
  ];
}
