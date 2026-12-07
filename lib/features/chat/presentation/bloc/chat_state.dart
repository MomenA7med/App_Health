part of 'chat_bloc.dart';

enum ChatStatus { loading, loaded, failed }

class ChatState extends Equatable {
  final ChatStatus status;

  /// Oldest first.
  final List<ChatMessageModel> messages;
  final int olderPage;
  final bool hasOlder;
  final bool isSending;

  /// Counters, so the screen can react to each send result once.
  final int sentCount;
  final int sendFailures;
  final ErrorApiModel? error;

  const ChatState({
    this.status = ChatStatus.loading,
    this.messages = const [],
    this.olderPage = 1,
    this.hasOlder = false,
    this.isSending = false,
    this.sentCount = 0,
    this.sendFailures = 0,
    this.error,
  });

  ChatState copyWith({
    ChatStatus? status,
    List<ChatMessageModel>? messages,
    int? olderPage,
    bool? hasOlder,
    bool? isSending,
    int? sentCount,
    int? sendFailures,
    ErrorApiModel? error,
  }) => ChatState(
    status: status ?? this.status,
    messages: messages ?? this.messages,
    olderPage: olderPage ?? this.olderPage,
    hasOlder: hasOlder ?? this.hasOlder,
    isSending: isSending ?? this.isSending,
    sentCount: sentCount ?? this.sentCount,
    sendFailures: sendFailures ?? this.sendFailures,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    messages,
    olderPage,
    hasOlder,
    isSending,
    sentCount,
    sendFailures,
    error,
  ];
}
