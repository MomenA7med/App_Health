import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:equatable/equatable.dart';

class ChatMessageModel extends Equatable {
  final String id;
  final String conversationId;
  final bool isMine;
  final String content;

  /// Null for a type this app version doesn't know.
  final ChatMessageType? type;
  final ChatMessageStatus status;
  final DateTime sentAt;

  const ChatMessageModel({
    required this.id,
    required this.conversationId,
    required this.isMine,
    required this.content,
    this.type = ChatMessageType.text,
    this.status = ChatMessageStatus.sent,
    required this.sentAt,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String? ?? '',
      conversationId: json['conversationId'] as String? ?? '',
      isMine: json['isMine'] as bool? ?? false,
      content: json['content'] as String? ?? '',
      type: ChatMessageType.fromApi(json['messageType']),
      status: ChatMessageStatus.fromApi(json['status']),
      sentAt:
          parseChatDate(json['sentAtUtc']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  List<Object?> get props => [
    id,
    conversationId,
    isMine,
    content,
    type,
    status,
    sentAt,
  ];
}
