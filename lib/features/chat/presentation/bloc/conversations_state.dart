part of 'conversations_bloc.dart';

enum ConversationsStatus { loading, loaded, failed }

class ConversationsState extends Equatable {
  final ConversationsStatus status;
  final List<ChatConversationModel> conversations;
  final int page;
  final bool hasNext;
  final bool unreadOnly;
  final ErrorApiModel? error;

  const ConversationsState({
    this.status = ConversationsStatus.loading,
    this.conversations = const [],
    this.page = 1,
    this.hasNext = false,
    this.unreadOnly = false,
    this.error,
  });

  /// The API has no unread filter, so it is applied to the loaded pages.
  List<ChatConversationModel> get visible => unreadOnly
      ? conversations.where((c) => c.unreadCount > 0).toList()
      : conversations;

  ConversationsState copyWith({
    ConversationsStatus? status,
    List<ChatConversationModel>? conversations,
    int? page,
    bool? hasNext,
    bool? unreadOnly,
    ErrorApiModel? error,
  }) => ConversationsState(
    status: status ?? this.status,
    conversations: conversations ?? this.conversations,
    page: page ?? this.page,
    hasNext: hasNext ?? this.hasNext,
    unreadOnly: unreadOnly ?? this.unreadOnly,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    conversations,
    page,
    hasNext,
    unreadOnly,
    error,
  ];
}
