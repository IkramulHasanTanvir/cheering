import 'package:cheering/features/address/domain/entities/address.dart';

/// The user's saved addresses. Mutations update the cached list right away,
/// so the next read shows the change without waiting for the network.
abstract interface class AddressRepository {
  /// Cached addresses first, then the server's when they changed.
  Stream<List<Address>> watchAddresses();

  Future<Address> create(AddressDraft draft);

  Future<Address> update(String id, AddressDraft draft);

  Future<void> delete(String id);

  Future<Address> setDefault(String id);
}
