import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/address/data/codecs/address_codecs.dart';
import 'package:cheering/features/address/data/sources/address_remote_source.dart';
import 'package:cheering/features/address/domain/entities/address.dart';
import 'package:cheering/features/address/domain/repositories/address_repository.dart';

final class RemoteAddressRepository implements AddressRepository {
  const RemoteAddressRepository(this._source, this._cache);

  final AddressRemoteSource _source;
  final CacheService _cache;

  @override
  Stream<List<Address>> watchAddresses() => _cache.watch(
    CacheKeys.addresses,
    policy: AppCachePolicies.addresses,
    codec: AddressCodecs.list,
    fetch: _source.getAddresses,
  );

  @override
  Future<Address> create(AddressDraft draft) async {
    final created = (await _source.create(draft)).getOrThrow();
    await _updateCached((list) => [...list, created]);
    return created;
  }

  @override
  Future<Address> update(String id, AddressDraft draft) async {
    final updated = (await _source.update(id, draft)).getOrThrow();
    await _updateCached(
      (list) => [for (final a in list) a.id == id ? updated : a],
    );
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    (await _source.delete(id)).getOrThrow();
    await _updateCached(
      (list) => [
        for (final a in list)
          if (a.id != id) a,
      ],
    );
  }

  @override
  Future<Address> setDefault(String id) async {
    final address = (await _source.setDefault(id)).getOrThrow();
    await _updateCached(
      (list) => [for (final a in list) a.copyWith(isDefault: a.id == id)],
    );
    return address;
  }

  /// Applies a change to the cached list so the next read is instant. With
  /// nothing cached, the next read simply fetches.
  Future<void> _updateCached(List<Address> Function(List<Address>) change) {
    final cached = _cache.read(CacheKeys.addresses, codec: AddressCodecs.list);
    if (cached == null) return Future.value();
    return _cache.put(
      CacheKeys.addresses,
      change(cached),
      policy: AppCachePolicies.addresses,
      codec: AddressCodecs.list,
    );
  }
}
