import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/cart/data/repositories/remote_cart_repository.dart';
import 'package:cheering/features/cart/data/sources/cart_remote_source.dart';
import 'package:cheering/features/cart/domain/repositories/cart_repository.dart';
import 'package:cheering/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:cheering/features/cart/presentation/bloc/checkout_bloc.dart';
import 'package:cheering/features/orders/orders.dart';
import 'package:cheering/features/payments/payments.dart';

/// Registers the cart and checkout feature.
void registerCartModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => CartRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<CartRepository>(
      () => RemoteCartRepository(
        getIt<CartRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    // App-wide: provided at the root with BlocProvider.value.
    ..registerLazySingleton(() => CartBloc(getIt<CartRepository>()))
    ..registerLazySingleton(
      () => CheckoutBloc(
        getIt<CartRepository>(),
        getIt<OrdersRepository>(),
        getIt<PaymentsRepository>(),
      ),
    );
}
