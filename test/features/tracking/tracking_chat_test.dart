import 'dart:async';

import 'package:cheering/core/errors/app_exception.dart';
import 'package:cheering/core/network/api_result.dart';
import 'package:cheering/core/network/i_api_client.dart';
import 'package:cheering/features/chat/domain/entities/chat.dart';
import 'package:cheering/features/chat/domain/repositories/chat_repository.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_event.dart';
import 'package:cheering/features/tracking/data/repositories/remote_tracking_repository.dart';
import 'package:cheering/features/tracking/data/sources/tracking_remote_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers GETs from a queue of JSON bodies (or failures).
final class _ScriptedApi implements IApiClient {
  _ScriptedApi(this.responses);

  final List<Object> responses;
  int calls = 0;

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    required T Function(dynamic json) fromJson,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    bool requiresAuth = true,
    dynamic cancelToken,
  }) async {
    final next =
        responses[calls++ < responses.length
            ? calls - 1
            : responses.length - 1];
    return next is AppException
        ? Failure(next)
        : Success(fromJson(next), statusCode: 200);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _tracking(String status) => {
  'data': {'order_id': 'o1', 'status': status},
};

ChatMessage _message(String id, {bool mine = false}) => ChatMessage(
  id: id,
  orderId: 'o1',
  body: 'm$id',
  createdAt: DateTime(2026),
  isMine: mine,
);

final class _FakeChat implements ChatRepository {
  StreamController<ChatThread>? controller;
  int subscriptions = 0;
  Object? sendError;
  ChatMessage? reply;
  Completer<void>? sendGate;

  @override
  Stream<ChatThread> watchThread(String orderId) {
    subscriptions++;
    controller = StreamController<ChatThread>();
    return controller!.stream;
  }

  @override
  Future<ChatMessage> send(String orderId, String body) async {
    await sendGate?.future;
    if (sendError != null) throw sendError!;
    return reply!;
  }
}

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 5));

void main() {
  group('RemoteTrackingRepository', () {
    test('refreshes while in progress and stops once delivered', () async {
      final api = _ScriptedApi([
        _tracking('PREPARING'),
        _tracking('PREPARING'), // unchanged: not emitted again
        _tracking('OUT_FOR_DELIVERY'),
        _tracking('DELIVERED'),
      ]);
      final repository = RemoteTrackingRepository(
        TrackingRemoteSource(api),
        refreshEvery: Duration.zero,
      );

      final statuses = await repository
          .watchTracking('o1')
          .map((t) => t.status)
          .toList();

      expect(statuses, ['PREPARING', 'OUT_FOR_DELIVERY', 'DELIVERED']);
      expect(api.calls, 4);
    });

    test('a failed refresh keeps the last position', () async {
      final api = _ScriptedApi([
        _tracking('OUT_FOR_DELIVERY'),
        const NetworkException(),
        _tracking('DELIVERED'),
      ]);
      final repository = RemoteTrackingRepository(
        TrackingRemoteSource(api),
        refreshEvery: Duration.zero,
      );

      final statuses = await repository
          .watchTracking('o1')
          .map((t) => t.status)
          .toList();

      expect(statuses, ['OUT_FOR_DELIVERY', 'DELIVERED']);
    });
  });

  group('ChatBloc', () {
    late _FakeChat chat;
    late ChatBloc bloc;

    setUp(() async {
      chat = _FakeChat();
      bloc = ChatBloc(chat)..add(const ChatOpened(orderId: 'o1'));
      await _settle();
      chat.controller!.add(
        ChatThread(orderId: 'o1', isOpen: true, messages: [_message('1')]),
      );
      await _settle();
    });
    tearDown(() => bloc.close());

    test('pausing stops listening; resuming starts again', () async {
      final first = chat.controller!;
      bloc.add(const ChatPaused());
      await _settle();
      expect(first.hasListener, isFalse);

      bloc.add(const ChatResumed());
      await _settle();
      expect(chat.subscriptions, 2);
      expect(chat.controller!.hasListener, isTrue);
    });

    test('a failed message stays visible across refreshes', () async {
      chat.sendError = const NetworkException();
      bloc.add(const ChatMessageSent('hello'));
      await _settle();

      chat.controller!.add(
        ChatThread(orderId: 'o1', isOpen: true, messages: [_message('1')]),
      );
      await _settle();

      final messages = bloc.state.thread!.messages;
      expect(messages.map((m) => m.body), ['m1', 'hello']);
      expect(messages.last.isFailed, isTrue);
      expect(bloc.state.sendFailure, isA<NetworkException>());
    });

    test('a message delivered by a poll first is not duplicated', () async {
      final sent = _message('2', mine: true);
      chat
        ..reply = sent
        ..sendGate = Completer<void>();
      bloc.add(const ChatMessageSent('m2'));
      await _settle();
      expect(bloc.state.thread!.messages.last.isSending, isTrue);

      // The poll brings the message back before send() answers.
      chat.controller!.add(
        ChatThread(
          orderId: 'o1',
          isOpen: true,
          messages: [_message('1'), sent],
        ),
      );
      await _settle();
      chat.sendGate!.complete();
      await _settle();

      final messages = bloc.state.thread!.messages;
      expect(messages.where((m) => m.id == '2'), hasLength(1));
      expect(messages.where((m) => m.isSending), isEmpty);
    });
  });
}
