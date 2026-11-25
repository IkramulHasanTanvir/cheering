import 'package:cheering/core/cache/json_codec.dart';
import 'package:cheering/core/utils/json_read.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';

/// JSON mapping for the order chat API and its cache.
abstract final class ChatCodecs {
  static const thread = JsonCodec<ChatThread>(
    decode: _thread,
    encode: _threadJson,
  );

  static const message = JsonCodec<ChatMessage>(
    decode: _message,
    encode: _messageJson,
  );

  static ChatThread _thread(Map<String, dynamic> json) => ChatThread(
    orderId: json.string('order_id'),
    isOpen: json.flag('is_open'),
    closedReason: json.stringOrNull('closed_reason'),
    counterpartyName: json.string('counterparty_name'),
    counterpartyRole: json.string('counterparty_role'),
    counterpartyAvatarUrl: json.stringOrNull('counterparty_avatar_url'),
    unreadCount: json.integer('unread_count'),
    messages: json.list('messages', _message),
  );

  static Map<String, dynamic> _threadJson(ChatThread t) => {
    'order_id': t.orderId,
    'is_open': t.isOpen,
    'closed_reason': t.closedReason,
    'counterparty_name': t.counterpartyName,
    'counterparty_role': t.counterpartyRole,
    'counterparty_avatar_url': t.counterpartyAvatarUrl,
    'unread_count': t.unreadCount,
    'messages': [
      for (final m in t.messages)
        if (!m.isSending && !m.isFailed) _messageJson(m),
    ],
  };

  static ChatMessage _message(Map<String, dynamic> json) => ChatMessage(
    id: json.string('id'),
    orderId: json.string('order_id'),
    senderRole: json.string('sender_role'),
    senderName: json.string('sender_name'),
    body: json.string('body'),
    createdAt: json.date('created_at')?.toLocal() ?? DateTime.now(),
    readAt: json.date('read_at')?.toLocal(),
    isMine: json.flag('is_mine'),
  );

  static Map<String, dynamic> _messageJson(ChatMessage m) => {
    'id': m.id,
    'order_id': m.orderId,
    'sender_role': m.senderRole,
    'sender_name': m.senderName,
    'body': m.body,
    'created_at': m.createdAt.toUtc().toIso8601String(),
    'read_at': m.readAt?.toUtc().toIso8601String(),
    'is_mine': m.isMine,
  };
}
