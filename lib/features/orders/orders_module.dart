import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/orders/data/repositories/remote_orders_repository.dart';
import 'package:cheering/features/orders/data/sources/orders_remote_source.dart';
import 'package:cheering/features/orders/domain/repositories/orders_repository.dart';
import 'package:cheering/features/orders/presentation/bloc/order_details_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/order_list_bloc.dart';
import 'package:cheering/features/orders/presentation/bloc/rate_order_bloc.dart';

/// Registers the orders feature. Its blocs are per screen (factories).
void registerOrdersModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => OrdersRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<OrdersRepository>(
      () => RemoteOrdersRepository(
        getIt<OrdersRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    ..registerFactory(() => OrderListBloc(getIt<OrdersRepository>()))
    ..registerFactory(() => OrderDetailsBloc(getIt<OrdersRepository>()))
    ..registerFactory(() => RateOrderBloc(getIt<OrdersRepository>()));
}
