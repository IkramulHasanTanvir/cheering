import 'package:get_it/get_it.dart';

import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/features/search/data/repositories/remote_search_repository.dart';
import 'package:cheering/features/search/data/sources/search_remote_source.dart';
import 'package:cheering/features/search/domain/repositories/search_repository.dart';
import 'package:cheering/features/search/presentation/bloc/search_bloc.dart';
import 'package:cheering/shared/location/delivery_location.dart';

/// Registers the search feature. The bloc is per screen (factory).
void registerSearchModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => SearchRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<SearchRepository>(
      () => RemoteSearchRepository(
        getIt<SearchRemoteSource>(),
        getIt<DeliveryLocation>(),
      ),
    )
    ..registerFactory(
      () => SearchBloc(getIt<SearchRepository>(), getIt<AppPreferences>()),
    );
}
