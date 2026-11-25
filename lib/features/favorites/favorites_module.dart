import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/favorites/data/repositories/remote_favorites_repository.dart';
import 'package:cheering/features/favorites/data/sources/favorites_remote_source.dart';
import 'package:cheering/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:cheering/features/favorites/presentation/bloc/favorites_bloc.dart';

/// Registers the favorites feature.
void registerFavoritesModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => FavoritesRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<FavoritesRepository>(
      () => RemoteFavoritesRepository(
        getIt<FavoritesRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    // App-wide: provided at the root with BlocProvider.value.
    ..registerLazySingleton(() => FavoritesBloc(getIt<FavoritesRepository>()));
}
