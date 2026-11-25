import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/cache/cache_store.dart';
import 'package:cheering/core/config/app_config.dart';
import 'package:cheering/core/l10n/locale_cubit.dart';
import 'package:cheering/core/network/dio_api_client.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/current_location_service.dart';
import 'package:cheering/core/services/map_location_service.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/core/storage/token_storage.dart';
import 'package:cheering/core/theme/theme_cubit.dart';

void setupCoreDependencies(
  GetIt getIt, {
  required CacheStore cacheStore,
  required TokenStorage tokens,
  required AppPreferences preferences,
}) {
  getIt
    ..registerSingleton(tokens)
    ..registerSingleton(preferences)
    ..registerLazySingleton(() => CacheService(cacheStore))
    ..registerLazySingleton(CurrentLocationService.new)
    ..registerFactory(MapLocationService.new)
    ..registerLazySingleton(() => AppRouterNotifier(preferences))
    ..registerLazySingleton(() => ThemeCubit(preferences))
    ..registerLazySingleton(() => LocaleCubit(preferences))
    ..registerLazySingleton<IApiClient>(
      () => DioApiClient(
        baseUrl: AppConfig.instance.baseUrl,
        getAccessToken: () => tokens.accessToken,
        getRefreshToken: () => tokens.refreshToken,
        onTokenRefreshed: (access, refresh) =>
            tokens.save(accessToken: access, refreshToken: refresh),
        // Refresh failed: drop the tokens and sign out. SessionManager reacts
        // to the sign-out and clears all user data.
        onLogout: () async {
          await tokens.clear();
          getIt<AppRouterNotifier>().signOut();
        },
      ),
    );
}
