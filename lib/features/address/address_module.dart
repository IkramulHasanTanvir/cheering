import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/features/address/data/repositories/remote_address_repository.dart';
import 'package:cheering/features/address/data/sources/address_remote_source.dart';
import 'package:cheering/features/address/domain/entities/active_address.dart';
import 'package:cheering/features/address/domain/repositories/address_repository.dart';
import 'package:cheering/features/address/presentation/bloc/address_bloc.dart';
import 'package:cheering/shared/location/delivery_location.dart';

/// Registers the address feature, including the app's [DeliveryLocation].
void registerAddressModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(ActiveAddress.new)
    ..registerLazySingleton<DeliveryLocation>(() => getIt<ActiveAddress>())
    ..registerLazySingleton(() => AddressRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<AddressRepository>(
      () => RemoteAddressRepository(
        getIt<AddressRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    // App-wide: provided at the root with BlocProvider.value.
    ..registerLazySingleton(
      () => AddressBloc(
        repository: getIt<AddressRepository>(),
        activeAddress: getIt<ActiveAddress>(),
        currentLocation: getIt<CurrentLocationService>(),
        mapLocation: getIt<MapLocationService>(),
      ),
    );
}
