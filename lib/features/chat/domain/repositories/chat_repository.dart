import 'package:cheering/features/chat/domain/entities/chat.dart';

abstract interface class ChatRepository {
  /// Cached thread first, then the server's, then new messages as they
  /// arrive while the chat is open. Ends when the chat closes.
  Stream<ChatThread> watchThread(String orderId);

  /// Sends [body] and returns the stored message.
  Future<ChatMessage> send(String orderId, String body);
}
