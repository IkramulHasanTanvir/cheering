import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/cache/hive_cache_service.dart';
import 'package:cheering/core/l10n/locale_cubit.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/core/services/active_location_service.dart';
import 'package:cheering/core/theme/theme_cubit.dart';
import 'package:get_it/get_it.dart';
import '../config/app_config.dart';
import '../network/dio_api_client.dart';
import '../network/i_api_client.dart';
import '../router/app_router_notifier.dart';
import '../storage/token_storage.dart';

void setupCoreDependencies(GetIt getIt) {
  getIt.registerLazySingleton<ActiveLocationService>(
    () => ActiveLocationService(),
  );
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
  getIt.registerLazySingleton<LocaleCubit>(() => LocaleCubit());
  getIt.registerLazySingleton<AppRouterNotifier>(() => AppRouterNotifier());
  getIt.registerLazySingleton<CurrentLocationService>(
    () => CurrentLocationService(),
  );
  getIt.registerFactory<MapLocationService>(() => MapLocationService());
  getIt.registerLazySingleton<CacheService>(() => HiveCacheService.instance);
  getIt.registerLazySingleton<IApiClient>(
    () => DioApiClient(
      baseUrl: AppConfig.instance.baseUrl,
      getAccessToken: () => TokenStorage.accessToken,
      getRefreshToken: () => TokenStorage.refreshToken,
      onTokenRefreshed: (newAccess, newRefresh) async {
        await TokenStorage.saveTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
        );
      },
      onLogout: () async {
        // Session expired (refresh failed). Clear user data so the next login
        // doesn't see this user's cached profile, cart, orders or addresses.
        await TokenStorage.clearTokens();
        await getIt<CacheService>().clear();
        getIt<ActiveLocationService>().clear();
        CurrentLocationService.clearCache();
        getIt<AppRouterNotifier>().updateAuth(isAuthenticated: false);
      },
    ),
  );
}
