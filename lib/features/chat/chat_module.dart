import 'package:get_it/get_it.dart';

import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/chat/data/repositories/remote_chat_repository.dart';
import 'package:cheering/features/chat/data/sources/chat_remote_source.dart';
import 'package:cheering/features/chat/domain/repositories/chat_repository.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_bloc.dart';

/// Registers order chat. The bloc is per screen (factory).
void registerChatModule(GetIt getIt) {
  getIt
    ..registerLazySingleton(() => ChatRemoteSource(getIt<IApiClient>()))
    ..registerLazySingleton<ChatRepository>(
      () => RemoteChatRepository(
        getIt<ChatRemoteSource>(),
        getIt<CacheService>(),
      ),
    )
    ..registerFactory(() => ChatBloc(getIt<ChatRepository>()));
}
