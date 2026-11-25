import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/address/data/codecs/address_codecs.dart';
import 'package:cheering/features/address/domain/entities/active_address.dart';
import 'package:cheering/features/address/domain/repositories/address_repository.dart';
import 'package:cheering/shared/location/delivery_location.dart';
import 'package:flutter_test/flutter_test.dart';

Address _address(String id, {bool isDefault = false}) => Address(
  id: id,
  latitude: 23.8,
  longitude: 90.4,
  label: 'L$id',
  isDefault: isDefault,
);

final class _FakeRepository implements AddressRepository {
  List<Address> server = [_address('a'), _address('b', isDefault: true)];
  final List<String> calls = [];

  @override
  Stream<List<Address>> watchAddresses() async* {
    yield server;
  }

  @override
  Future<Address> create(AddressDraft draft) async {
    calls.add('create');
    final created = _address('new');
    server = [...server, created];
    return created;
  }

  @override
  Future<Address> update(String id, AddressDraft draft) async =>
      server.firstWhere((a) => a.id == id);

  @override
  Future<void> delete(String id) async {
    calls.add('delete $id');
    server = [
      for (final a in server)
        if (a.id != id) a,
    ];
  }

  @override
  Future<Address> setDefault(String id) async {
    calls.add('default $id');
    server = [for (final a in server) a.copyWith(isDefault: a.id == id)];
    return server.firstWhere((a) => a.id == id);
  }
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('AddressCodecs', () {
    test('reads every list envelope the API uses', () {
      final item = {'id': 'x', 'latitude': '23.8', 'longitude': 90.4};
      for (final response in [
        {
          'data': [item],
        },
        {
          'data': {
            'addresses': [item],
          },
        },
        {
          'data': {
            'items': [item],
          },
        },
        [item],
      ]) {
        final list = AddressCodecs.listFrom(response);
        expect(list.single.id, 'x', reason: '$response');
        expect(list.single.latitude, 23.8, reason: 'decimal as string');
      }
      expect(AddressCodecs.listFrom({'data': null}), isEmpty);
    });

    test('round-trips through the cache', () {
      final list = [_address('a', isDefault: true)];
      expect(AddressCodecs.list.decode(AddressCodecs.list.encode(list)), list);
    });
  });

  test('formattedAddress does not repeat the city', () {
    const address = Address(
      id: '1',
      latitude: 0,
      longitude: 0,
      apartment: 'Flat 3',
      streetAddress: 'Road 5, Banani',
      city: 'Banani',
    );
    expect(address.formattedAddress, 'Flat 3, Road 5, Banani');
  });

  group('AddressBloc', () {
    late _FakeRepository repository;
    late ActiveAddress active;
    late AddressBloc bloc;

    setUp(() {
      repository = _FakeRepository();
      active = ActiveAddress();
      bloc = AddressBloc(
        repository: repository,
        activeAddress: active,
        currentLocation: CurrentLocationService(),
        mapLocation: MapLocationService(),
      );
    });
    tearDown(() => bloc.close());

    test('loading selects the default and publishes it', () async {
      bloc.add(const AddressesRequested());
      await _settle();

      expect(bloc.state.activeDefaultId, 'b');
      expect(active.address?.id, 'b');
      final DeliveryLocation location = active;
      expect(location.point, const GeoPoint(23.8, 90.4));
    });

    test('changing the default switches immediately and persists', () async {
      bloc.add(const AddressesRequested());
      await _settle();

      bloc.add(const DefaultAddressChanged('a'));
      expect(
        await bloc.stream.firstWhere((s) => s.activeDefaultId == 'a'),
        isNotNull,
      );
      await _settle();
      await _settle();

      expect(repository.calls, ['default a']);
      expect(bloc.state.mutationStatus, AddressMutationStatus.success);
      expect(active.address?.id, 'a');
    });

    test('mutations run in order', () async {
      bloc
        ..add(const AddressDeleted('a'))
        ..add(const DefaultAddressChanged('b'));
      await _settle();
      await _settle();
      await _settle();

      expect(repository.calls, ['delete a', 'default b']);
    });

    test('clearing forgets the previous user', () async {
      bloc.add(const AddressesRequested());
      await _settle();

      bloc.add(const AddressesCleared());
      await _settle();

      expect(bloc.state.addresses, isEmpty);
      // The location placeholder never counts as a delivery point.
      expect(active.point, isNull);
    });
  });
}
