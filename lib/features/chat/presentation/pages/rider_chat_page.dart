import 'package:cheering/core/utils/assets/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cheering/core/helpers/toast_message_helper.dart';
import 'package:cheering/core/utils/app_date_formatter.dart';
import 'package:cheering/core/widgets/widgets.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_event.dart';
import 'package:cheering/features/chat/presentation/bloc/chat_state.dart';
import 'package:cheering/features/chat/presentation/widgets/chat_app_bar.dart';
import 'package:cheering/features/chat/presentation/widgets/chat_input_bar.dart';
import 'package:cheering/features/chat/presentation/widgets/chat_loading_widget.dart';

class RiderChatPage extends StatefulWidget {
  const RiderChatPage({super.key});

  @override
  State<RiderChatPage> createState() => _RiderChatPageState();
}

class _RiderChatPageState extends State<RiderChatPage> {
  final ScrollController _scrollController = ScrollController();

  /// New messages are only checked for while the app is visible.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onHide: () => context.read<ChatBloc>().add(const ChatPaused()),
    onShow: () => context.read<ChatBloc>().add(const ChatResumed()),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _jumpToBottom();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _jumpToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients &&
            _scrollController.offset <
                _scrollController.position.maxScrollExtent) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(String body) {
    context.read<ChatBloc>().add(ChatMessageSent(body));
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChatBloc, ChatState>(
      listenWhen: (previous, current) =>
          current.sendFailure != null &&
          current.sendFailure != previous.sendFailure,
      listener: (context, state) {
        if (state.sendFailure case final failure?) {
          ToastMessageHelper.show(failure.localized(context.l10n));
        }
      },
      builder: (context, state) {
        final thread = state.thread;
        final rider = state.rider;
        return SliverScaffold(
          backgroundColor: context.colors.bgSecondary,
          scrollController: _scrollController,
          isNavWrap: false,
          extendBody: false,
          appBar: ChatAppBar(rider: rider),
          bodyList: switch (state.status) {
            ChatStatus.initial ||
            ChatStatus.loading => [const ChatLoadingWidget()],
            ChatStatus.failure => [
              EmptyState(
                icon: Assets.icons.chat.svg(),
                message:
                    state.failure?.localized(context.l10n) ??
                    context.l10n.errorGeneric,
              ),
            ],

            ChatStatus.success when (state.thread?.messages.isEmpty ?? true) =>
              [
                EmptyState(
                  icon: Assets.icons.chat.svg(),
                  message: context.l10n.noMessagesYet,
                ),
              ],
            ChatStatus.success => [
              SliverList.builder(
                itemCount: state.thread!.messages.length,
                itemBuilder: (context, index) {
                  final msg = state.thread!.messages[index];
                  final timeStr = AppDateFormatter.formatTime(msg.createdAt);
                  return ChatBubbleMessage(
                    key: ValueKey(msg.id),
                    time: timeStr,
                    text: msg.body,
                    isMe: msg.isMine,
                    isSeen: msg.readAt != null,
                    status: msg.isSending
                        ? 'pending'
                        : (msg.isFailed ? 'failed' : 'sent'),
                  );
                },
              ),
              SizedBox(height: 16.h),
            ],
          },
          bottomNavigationBar: ChatInputBar(
            closedReason: thread?.closedReason,
            onSend: _sendMessage,
            onInputTap: () {
              Future.delayed(
                const Duration(milliseconds: 250),
                _scrollToBottom,
              );
            },
          ),
        );
      },
    );
  }
}
