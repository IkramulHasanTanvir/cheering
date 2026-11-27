import 'package:get_it/get_it.dart';

import 'package:cheering/app/di/core_dependencies.dart';
import 'package:cheering/app/session/pending_payment_resumer.dart';
import 'package:cheering/app/session/session_manager.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/cache/cache_store.dart';
import 'package:cheering/core/router/app_router_notifier.dart';
import 'package:cheering/core/services/notification_service.dart';
import 'package:cheering/core/storage/app_preferences.dart';
import 'package:cheering/core/storage/token_storage.dart';
import 'package:cheering/features/address/address.dart';
import 'package:cheering/features/authentication/authentication.dart';
import 'package:cheering/features/cart/cart.dart';
import 'package:cheering/features/favorites/favorites.dart';
import 'package:cheering/features/food/food.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/payments/payments.dart';
import 'package:cheering/features/search/search.dart';
import 'package:cheering/features/tracking/tracking.dart';
import 'package:cheering/features/chat/chat.dart';
import 'package:cheering/features/profile/profile.dart';

/// Registers every dependency of the app. Storage that needs async opening is
/// opened by `bootstrap()` and passed in.
void configureDependencies(
  GetIt getIt, {
  required CacheStore cacheStore,
  required TokenStorage tokens,
  required AppPreferences preferences,
  required BiometricStore biometricStore,
}) {
  setupCoreDependencies(
    getIt,
    cacheStore: cacheStore,
    tokens: tokens,
    preferences: preferences,
  );
  registerProfileModule(getIt);
  registerAddressModule(getIt);
  registerAuthenticationModule(getIt, biometricStore: biometricStore);
  registerFoodModule(getIt);
  registerFavoritesModule(getIt);
  registerCartModule(getIt);
  registerOrdersModule(getIt);
  registerPaymentsModule(getIt);
  registerTrackingModule(getIt);
  registerSearchModule(getIt);
  registerChatModule(getIt);

  getIt
    ..registerLazySingleton(
      () => PendingPaymentResumer(getIt<PaymentsRepository>()),
    )
    ..registerLazySingleton(
      () => SessionManager(
        auth: getIt<AppRouterNotifier>(),
        cache: getIt<CacheService>(),
        profile: getIt<ProfileBloc>(),
        cart: getIt<CartBloc>(),
        address: getIt<AddressBloc>(),
        favorites: getIt<FavoritesBloc>(),
        pushTokens: const FirebasePushTokens(),
        pendingPayment: getIt<PendingPaymentResumer>(),
      ),
    );
}
