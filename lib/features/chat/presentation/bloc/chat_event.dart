import 'package:cheering/shared/delivery/rider.dart';

sealed class ChatEvent {
  const ChatEvent();
}

/// Starts, pauses or resumes following the conversation. Only the latest
/// of these is active, so pausing stops polling right away.
sealed class ChatSubscriptionEvent extends ChatEvent {
  const ChatSubscriptionEvent();
}

final class ChatOpened extends ChatSubscriptionEvent {
  const ChatOpened({required this.orderId, this.rider});

  final String orderId;

  /// Shown in the header; known when opened from tracking.
  final Rider? rider;
}

/// The app went to the background: stop checking for messages.
final class ChatPaused extends ChatSubscriptionEvent {
  const ChatPaused();
}

/// The app is visible again: catch up and keep checking.
final class ChatResumed extends ChatSubscriptionEvent {
  const ChatResumed();
}

/// The user sent a message. Messages are sent one after another, in order.
final class ChatMessageSent extends ChatEvent {
  const ChatMessageSent(this.body);

  final String body;
}
