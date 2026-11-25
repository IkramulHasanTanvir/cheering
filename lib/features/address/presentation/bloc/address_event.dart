import 'package:cheering/features/address/domain/entities/address.dart';

sealed class AddressEvent {
  const AddressEvent();
}

/// The saved addresses should be (re)loaded.
final class AddressesRequested extends AddressEvent {
  const AddressesRequested();
}

/// Find the device's location for the "current location" row.
final class CurrentLocationRequested extends AddressEvent {
  const CurrentLocationRequested();
}

/// The user picked a spot on the map to use as their current location.
final class CurrentLocationPicked extends AddressEvent {
  const CurrentLocationPicked(this.address);

  final Address address;
}

/// The user chose which address to deliver to.
final class ActiveAddressSelected extends AddressEvent {
  const ActiveAddressSelected(this.id);

  final String id;
}

/// The UI consumed the last save/delete result.
final class AddressMutationReset extends AddressEvent {
  const AddressMutationReset();
}

/// The session ended; forget the previous user's addresses.
final class AddressesCleared extends AddressEvent {
  const AddressesCleared();
}

/// A change on the server. Changes run one after another, in order.
sealed class AddressMutation extends AddressEvent {
  const AddressMutation();
}

final class AddressSaved extends AddressMutation {
  const AddressSaved({required this.draft, this.addressId});

  final AddressDraft draft;

  /// `null` creates a new address.
  final String? addressId;
}

final class AddressDeleted extends AddressMutation {
  const AddressDeleted(this.id);

  final String id;
}

final class DefaultAddressChanged extends AddressMutation {
  const DefaultAddressChanged(this.id);

  final String id;
}
