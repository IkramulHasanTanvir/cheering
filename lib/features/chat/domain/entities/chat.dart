import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

/// The conversation between the customer and the rider of one order.
@immutable
final class ChatThread extends Equatable {
  const ChatThread({
    required this.orderId,
    this.isOpen = false,
    this.closedReason,
    this.counterpartyName = '',
    this.counterpartyRole = '',
    this.counterpartyAvatarUrl,
    this.unreadCount = 0,
    this.messages = const [],
  });

  final String orderId;

  /// Chat closes when the order ends; no more messages can be sent.
  final bool isOpen;
  final String? closedReason;
  final String counterpartyName;
  final String counterpartyRole;
  final String? counterpartyAvatarUrl;
  final int unreadCount;
  final List<ChatMessage> messages;

  ChatThread withMessages(List<ChatMessage> messages) => ChatThread(
    orderId: orderId,
    isOpen: isOpen,
    closedReason: closedReason,
    counterpartyName: counterpartyName,
    counterpartyRole: counterpartyRole,
    counterpartyAvatarUrl: counterpartyAvatarUrl,
    unreadCount: unreadCount,
    messages: messages,
  );

  @override
  List<Object?> get props => [
    orderId,
    isOpen,
    closedReason,
    counterpartyName,
    counterpartyRole,
    counterpartyAvatarUrl,
    unreadCount,
    messages,
  ];
}

@immutable
final class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.orderId,
    required this.body,
    required this.createdAt,
    this.senderRole = '',
    this.senderName = '',
    this.readAt,
    this.isMine = false,
    this.isSending = false,
    this.isFailed = false,
  });

  final String id;
  final String orderId;
  final String senderRole;
  final String senderName;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;
  final bool isMine;

  /// Shown immediately, not yet confirmed by the server.
  final bool isSending;
  final bool isFailed;

  ChatMessage copyWith({bool? isSending, bool? isFailed}) => ChatMessage(
    id: id,
    orderId: orderId,
    senderRole: senderRole,
    senderName: senderName,
    body: body,
    createdAt: createdAt,
    readAt: readAt,
    isMine: isMine,
    isSending: isSending ?? this.isSending,
    isFailed: isFailed ?? this.isFailed,
  );

  @override
  List<Object?> get props => [
    id,
    orderId,
    senderRole,
    senderName,
    body,
    createdAt,
    readAt,
    isMine,
    isSending,
    isFailed,
  ];
}
