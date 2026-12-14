import 'package:get_it/get_it.dart';

import '../../features/in_app_messages/data/datasources/in_app_message_remote_source.dart';
import '../../features/in_app_messages/data/repositories/in_app_message_repository_impl.dart';
import '../../features/in_app_messages/domain/repositories/i_in_app_message_repository.dart';
import '../../features/in_app_messages/domain/usecases/get_in_app_messages_usecase.dart';
import '../network/i_api_client.dart';

void setupInAppMessageDependencies(GetIt getIt) {
  getIt.registerLazySingleton<InAppMessageRemoteSource>(
    () => InAppMessageRemoteSource(getIt<IApiClient>()),
  );
  getIt.registerLazySingleton<IInAppMessageRepository>(
    () => InAppMessageRepositoryImpl(getIt<InAppMessageRemoteSource>()),
  );
  getIt.registerLazySingleton(
    () => GetInAppMessagesUseCase(getIt<IInAppMessageRepository>()),
  );
}
