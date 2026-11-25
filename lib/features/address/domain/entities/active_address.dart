import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/shared/location/delivery_location.dart';

/// The address the app currently delivers to.
///
/// `AddressBloc` is the source of truth and keeps this in sync; other
/// features read it through [DeliveryLocation] without depending on the
/// address feature.
final class ActiveAddress implements DeliveryLocation {
  Address? _address;

  Address? get address => _address;

  @override
  GeoPoint? get point => switch (_address) {
    final address? when address.hasLocation => address.point,
    _ => null,
  };

  void set(Address address) => _address = address;

  void clear() => _address = null;
}
