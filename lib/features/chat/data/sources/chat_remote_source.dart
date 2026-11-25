import 'package:cheering/core/config/api_endpoints.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/chat/data/codecs/chat_codecs.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';

final class ChatRemoteSource {
  const ChatRemoteSource(this._client);

  final IApiClient _client;

  Future<ApiResult<ChatThread>> thread(String orderId) => _client.get(
    ApiEndpoints.orderMessages(orderId),
    fromJson: (json) => ChatCodecs.thread.decode(_data(json)),
  );

  Future<ApiResult<ChatMessage>> send(String orderId, String body) =>
      _client.post(
        ApiEndpoints.orderMessages(orderId),
        body: {'body': body},
        fromJson: (json) => ChatCodecs.message.decode(
          _data(json).object('message') ?? const {},
        ),
      );

  static Map<String, dynamic> _data(dynamic json) =>
      (json as Map<String, dynamic>).object('data') ?? const {};
}
