import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/address/domain/entities/address.dart';

/// JSON mapping for the address API and its cache.
abstract final class AddressCodecs {
  static const address = JsonCodec<Address>(
    decode: _address,
    encode: _addressJson,
  );

  /// Cached as `{data: [...]}`.
  static final list = address.list;

  /// Reads the list from `{data: [...]}`, `{data: {addresses|items|data: [...]}}`
  /// or a bare list, without throwing on anything else.
  static List<Address> listFrom(dynamic response) {
    final node = switch (response) {
      final Map<String, dynamic> map => map['data'],
      _ => response,
    };
    final items = switch (node) {
      final Map<String, dynamic> map =>
        map['addresses'] ?? map['items'] ?? map['data'],
      _ => node,
    };
    return [
      if (items is List)
        for (final item in items)
          if (item is Map<String, dynamic>) _address(item),
    ];
  }

  /// Reads one address from `{data: {...}}`.
  static Address from(dynamic response) =>
      _address((response as Map<String, dynamic>).object('data') ?? const {});

  static Map<String, dynamic> draftJson(
    AddressDraft draft, {
    bool isDefault = false,
  }) => {
    'type': draft.type.name.toUpperCase(),
    'label': ?draft.label,
    'street_address': ?draft.streetAddress,
    'apartment': ?draft.apartment,
    'landmark': ?draft.landmark,
    'city': ?draft.city,
    'postal_code': ?draft.postalCode,
    'contact_phone': ?draft.contactPhone,
    'latitude': draft.latitude,
    'longitude': draft.longitude,
    'is_default': isDefault,
  };

  static Address _address(Map<String, dynamic> json) => Address(
    id: json.string('id'),
    type:
        AddressType.values.asNameMap()[json.string('type').toLowerCase()] ??
        AddressType.unknown,
    label: json.stringOrNull('label'),
    streetAddress: json.stringOrNull('street_address'),
    apartment: json.stringOrNull('apartment'),
    landmark: json.stringOrNull('landmark'),
    city: json.stringOrNull('city'),
    postalCode: json.stringOrNull('postal_code'),
    contactPhone: json.stringOrNull('contact_phone'),
    // Decimal columns arrive as strings; `number` accepts both.
    latitude: json.number('latitude'),
    longitude: json.number('longitude'),
    isDefault: json.flag('is_default'),
  );

  static Map<String, dynamic> _addressJson(Address a) => {
    'id': a.id,
    'type': a.type.name.toUpperCase(),
    'label': a.label,
    'street_address': a.streetAddress,
    'apartment': a.apartment,
    'landmark': a.landmark,
    'city': a.city,
    'postal_code': a.postalCode,
    'contact_phone': a.contactPhone,
    'latitude': a.latitude,
    'longitude': a.longitude,
    'is_default': a.isDefault,
  };
}
