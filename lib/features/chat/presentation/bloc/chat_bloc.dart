import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';
import 'package:cheering/features/chat/domain/repositories/chat_repository.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_event.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_state.dart';

final class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc(this._chat) : super(const ChatState()) {
    on<ChatSubscriptionEvent>(_onSubscription, transformer: restartable());
    on<ChatMessageSent>(_onMessageSent, transformer: sequential());
  }

  final ChatRepository _chat;

  Future<void> _onSubscription(
    ChatSubscriptionEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (event is ChatPaused) return; // Cancelling the previous one is enough.
    if (event case ChatOpened(:final orderId, :final rider)) {
      emit(
        state.copyWith(
          orderId: orderId,
          rider: rider,
          status: state.thread == null ? ChatStatus.loading : state.status,
        ),
      );
    }
    if (state.orderId.isEmpty) return;

    await emit.forEach<ChatThread>(
      _chat.watchThread(state.orderId),
      onData: (thread) => state.copyWith(
        status: ChatStatus.success,
        thread: thread.withMessages([...thread.messages, ..._unsent()]),
      ),
      onError: (error, _) => state.copyWith(
        status: state.thread == null ? ChatStatus.failure : state.status,
        failure: AppException.from(error),
      ),
    );
  }

  /// Messages still on their way, or that failed: kept when the server's
  /// version of the thread arrives.
  List<ChatMessage> _unsent() => [
    for (final m in state.thread?.messages ?? const <ChatMessage>[])
      if (m.isSending || m.isFailed) m,
  ];

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final body = event.body.trim();
    final thread = state.thread;
    if (body.isEmpty || thread == null) return;

    final pending = ChatMessage(
      id: 'pending_${DateTime.now().microsecondsSinceEpoch}',
      orderId: state.orderId,
      senderRole: 'CUSTOMER',
      senderName: 'You',
      body: body,
      createdAt: DateTime.now(),
      isMine: true,
      isSending: true,
    );
    // Shown right away; replaced by the server's copy below.
    emit(
      state.copyWith(
        isSending: true,
        thread: thread.withMessages([...thread.messages, pending]),
      ),
    );

    /// Swaps the pending bubble for the server's message (or marks it
    /// failed). Skips the swap when a poll already delivered that message.
    ChatState replacePending(ChatMessage? sent, {AppException? failure}) {
      final current = state.thread!;
      final delivered =
          sent != null && current.messages.any((m) => m.id == sent.id);
      return state.copyWith(
        isSending: false,
        sendFailure: failure,
        thread: current.withMessages([
          for (final m in current.messages)
            if (m.id != pending.id)
              m
            else if (sent == null)
              m.copyWith(isSending: false, isFailed: true)
            else if (!delivered)
              sent,
        ]),
      );
    }

    try {
      final sent = await _chat.send(state.orderId, body);
      emit(replacePending(sent));
    } catch (error) {
      emit(replacePending(null, failure: AppException.from(error)));
    }
  }
}
