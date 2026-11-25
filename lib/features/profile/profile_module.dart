import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/profile/data/repositories/remote_profile_repository.dart';
import 'package:cheering/features/profile/data/sources/profile_remote_source.dart';
import 'package:cheering/features/profile/domain/repositories/profile_repository.dart';
import 'package:cheering/features/profile/presentation/bloc/profile_bloc.dart';

/// Registers the profile feature.
void registerProfileModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => ProfileRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<ProfileRepository>(
      () => RemoteProfileRepository(
        getIt<ProfileRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    // App-wide: provided at the root with BlocProvider.value.
    ..registerLazySingleton(() => ProfileBloc(getIt<ProfileRepository>()));
}
