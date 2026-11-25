import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';
import 'package:cheering/shared/delivery/rider.dart';

enum ChatStatus { initial, loading, success, failure }

@immutable
final class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.orderId = '',
    this.rider,
    this.thread,
    this.isSending = false,
    this.failure,
    this.sendFailure,
  });

  final ChatStatus status;
  final String orderId;
  final Rider? rider;
  final ChatThread? thread;
  final bool isSending;
  final AppException? failure;

  /// The last message that could not be sent. Shown once as a toast.
  final AppException? sendFailure;

  ChatState copyWith({
    ChatStatus? status,
    String? orderId,
    Rider? rider,
    ChatThread? thread,
    bool? isSending,
    AppException? failure,
    AppException? sendFailure,
  }) => ChatState(
    status: status ?? this.status,
    orderId: orderId ?? this.orderId,
    rider: rider ?? this.rider,
    thread: thread ?? this.thread,
    isSending: isSending ?? this.isSending,
    failure: failure ?? this.failure,
    sendFailure: sendFailure ?? this.sendFailure,
  );

  @override
  List<Object?> get props => [
    status,
    orderId,
    rider,
    thread,
    isSending,
    failure,
    sendFailure,
  ];
}
