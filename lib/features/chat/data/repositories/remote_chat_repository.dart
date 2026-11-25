import 'package:cheering/core/cache/cache_keys.dart';
import 'package:cheering/core/cache/cache_policy.dart';
import 'package:cheering/core/cache/cache_service.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/features/chat/data/codecs/chat_codecs.dart';
import 'package:cheering/features/chat/data/sources/chat_remote_source.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';
import 'package:cheering/features/chat/domain/repositories/chat_repository.dart';

final class RemoteChatRepository implements ChatRepository {
  const RemoteChatRepository(
    this._source,
    this._cache, {
    this.pollEvery = const Duration(seconds: 4),
  });

  final ChatRemoteSource _source;
  final CacheService _cache;

  /// How often an open chat checks for new messages.
  final Duration pollEvery;

  @override
  Stream<ChatThread> watchThread(String orderId) async* {
    final key = CacheKeys.orderMessages(orderId);
    ChatThread? latest;
    await for (final thread in _cache.watch(
      key,
      policy: AppCachePolicies.orderMessages,
      codec: ChatCodecs.thread,
      fetch: () => _source.thread(orderId),
    )) {
      yield latest = thread;
    }

    // Poll while the chat is open. Cancelling the subscription (screen
    // closed or app in the background) stops the loop.
    while (latest == null || latest.isOpen) {
      await Future<void>.delayed(pollEvery);
      final result = await _source.thread(orderId);
      if (result case Success(:final data) when data != latest) {
        latest = data;
        // Written only when something changed, not on every poll.
        await _cache.put(
          key,
          data,
          policy: AppCachePolicies.orderMessages,
          codec: ChatCodecs.thread,
        );
        yield data;
      }
    }
  }

  @override
  Future<ChatMessage> send(String orderId, String body) async =>
      (await _source.send(orderId, body)).getOrThrow();
}
