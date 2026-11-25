import 'package:get_it/get_it.dart';

import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/core/storage/token_storage.dart';
import 'package:cheering/features/authentication/data/repositories/remote_auth_repository.dart';
import 'package:cheering/features/authentication/data/services/biometric_key_service.dart';
import 'package:cheering/features/authentication/data/services/google_auth_service.dart';
import 'package:cheering/features/authentication/data/sources/auth_remote_source.dart';
import 'package:cheering/features/authentication/data/sources/biometric_store.dart';
import 'package:cheering/features/authentication/data/sources/device_biometrics.dart';
import 'package:cheering/features/authentication/domain/repositories/auth_repository.dart';
import 'package:cheering/features/authentication/domain/repositories/biometrics.dart';
import 'package:cheering/features/authentication/presentation/bloc/auth_bloc.dart';

export 'package:cheering/features/authentication/data/sources/biometric_store.dart'
    show BiometricStore;

/// Registers the authentication feature. [biometricStore] is opened during
/// start-up because it reads the keystore asynchronously.
void registerAuthenticationModule(
  GetIt getIt, {
  required BiometricStore biometricStore,
}) {
  getIt
    ..registerLazySingleton(() => AuthRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton(
      () => DeviceBiometrics(
        getIt<AuthRemoteSource>(),
        biometricStore,
        const BiometricKeyService(),
      ),
    )
    ..registerLazySingleton<Biometrics>(() => getIt<DeviceBiometrics>())
    ..registerLazySingleton<AuthRepository>(
      () => RemoteAuthRepository(
        getIt<AuthRemoteSource>(),
        getIt<TokenStorage>(),
        const GoogleAuthService(),
        getIt<DeviceBiometrics>(),
      ),
    )
    // App-wide: provided at the root with BlocProvider.value.
    ..registerLazySingleton(
      () => AuthBloc(
        getIt<AuthRepository>(),
        getIt<Biometrics>(),
        getIt<AppRouterNotifier>(),
        const FirebasePushTokens(),
      ),
    );
}
