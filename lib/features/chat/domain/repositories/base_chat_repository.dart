import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/data/models/chat_page_model.dart';

abstract class BaseChatRepository {
  Future<ChatPageModel<ChatConversationModel>> getConversations({
    int page,
    int pageSize,
  });

  Future<ChatPageModel<ChatMessageModel>> getMessages(
    String conversationId, {
    int page,
    int pageSize,
  });

  /// Returns the existing conversation with this target, or creates one.
  Future<ChatConversationModel> startConversation(
    ChatTargetType targetType,
    String targetId,
  );
}
