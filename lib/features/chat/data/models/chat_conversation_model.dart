import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:equatable/equatable.dart';

class ChatConversationModel extends Equatable {
  final String id;
  final ChatTargetType? targetType;
  final String targetId;
  final String counterpartyName;
  final String subtitle;
  final String? logoUrl;
  final String? avatarUrl;
  final String lastMessagePreview;
  final ChatMessageType? lastMessageType;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final DateTime? createdAt;

  const ChatConversationModel({
    required this.id,
    this.targetType,
    this.targetId = '',
    required this.counterpartyName,
    this.subtitle = '',
    this.logoUrl,
    this.avatarUrl,
    this.lastMessagePreview = '',
    this.lastMessageType,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.createdAt,
  });

  factory ChatConversationModel.fromJson(Map<String, dynamic> json) {
    return ChatConversationModel(
      id: json['id'] as String? ?? '',
      targetType: ChatTargetType.fromApi(json['targetType']),
      targetId: json['targetId'] as String? ?? '',
      counterpartyName: json['counterpartyName'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      lastMessagePreview: json['lastMessagePreview'] as String? ?? '',
      lastMessageType: ChatMessageType.fromApi(json['lastMessageType']),
      lastMessageAt: parseChatDate(json['lastMessageAtUtc']),
      unreadCount: parseChatInt(json['unreadCount']),
      createdAt: parseChatDate(json['createdAtUtc']),
    );
  }

  /// Logo first (providers), then the person's picture.
  String? get imageUrl {
    for (final String? url in [logoUrl, avatarUrl]) {
      if (url != null && url.trim().isNotEmpty) return url.trim();
    }
    return null;
  }

  ChatConversationModel markedRead() => ChatConversationModel(
    id: id,
    targetType: targetType,
    targetId: targetId,
    counterpartyName: counterpartyName,
    subtitle: subtitle,
    logoUrl: logoUrl,
    avatarUrl: avatarUrl,
    lastMessagePreview: lastMessagePreview,
    lastMessageType: lastMessageType,
    lastMessageAt: lastMessageAt,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [
    id,
    targetType,
    targetId,
    counterpartyName,
    subtitle,
    logoUrl,
    avatarUrl,
    lastMessagePreview,
    lastMessageType,
    lastMessageAt,
    unreadCount,
    createdAt,
  ];
}
