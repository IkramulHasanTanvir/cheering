import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/payments/data/repositories/remote_payments_repository.dart';
import 'package:cheering/features/payments/data/sources/payments_remote_source.dart';
import 'package:cheering/features/payments/data/sources/pending_payment_store.dart';
import 'package:cheering/features/payments/domain/repositories/payments_repository.dart';

/// Registers the payments feature.
void registerPaymentsModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => PaymentsRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<PendingPaymentStore>(HivePendingPaymentStore.new)
    ..registerLazySingleton<PaymentsRepository>(
      () => RemotePaymentsRepository(
        getIt<PaymentsRemoteSource>(),
        getIt<PendingPaymentStore>(),
        getIt<CacheService>(),
      ),
    );
}
