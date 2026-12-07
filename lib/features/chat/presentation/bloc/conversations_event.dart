part of 'conversations_bloc.dart';

sealed class ConversationsEvent {
  const ConversationsEvent();
}

class LoadConversationsEvent extends ConversationsEvent {
  const LoadConversationsEvent();
}

class LoadMoreConversationsEvent extends ConversationsEvent {
  const LoadMoreConversationsEvent();
}

class ChangeConversationsFilterEvent extends ConversationsEvent {
  final bool unreadOnly;

  const ChangeConversationsFilterEvent(this.unreadOnly);
}
