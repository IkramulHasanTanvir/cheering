import 'package:get_it/get_it.dart';

import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/services/directions_api_client.dart';
import 'package:cheering/features/tracking/data/repositories/remote_tracking_repository.dart';
import 'package:cheering/features/tracking/data/sources/tracking_remote_source.dart';
import 'package:cheering/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:cheering/features/tracking/presentation/bloc/order_tracking_bloc.dart';

/// Registers live order tracking. The bloc is per screen (factory).
void registerTrackingModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(DirectionsApiClient.new)
    ..registerLazySingleton(() => TrackingRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<TrackingRepository>(
      () => RemoteTrackingRepository(getIt<TrackingRemoteSource>()),
    )
    ..registerFactory(() => OrderTrackingBloc(getIt<TrackingRepository>()));
}
