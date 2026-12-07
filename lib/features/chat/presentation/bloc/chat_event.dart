part of 'chat_bloc.dart';

sealed class ChatEvent {
  const ChatEvent();
}

class LoadChatEvent extends ChatEvent {
  const LoadChatEvent();
}

class RefreshChatEvent extends ChatEvent {
  const RefreshChatEvent();
}

class LoadOlderMessagesEvent extends ChatEvent {
  const LoadOlderMessagesEvent();
}

class SendChatMessageEvent extends ChatEvent {
  final String text;

  const SendChatMessageEvent(this.text);
}
