import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/chat/data/datasources/chat_api_manager.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/data/models/chat_page_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';

class ChatRepository implements BaseChatRepository {
  final ChatApiManager apiManager;

  ChatRepository(this.apiManager);

  @override
  Future<ChatPageModel<ChatConversationModel>> getConversations({
    int page = 1,
    int pageSize = 20,
  }) => _request(
    (success, fail) =>
        apiManager.getConversationsApi(page, pageSize, success, fail),
  );

  @override
  Future<ChatPageModel<ChatMessageModel>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 30,
  }) => _request(
    (success, fail) => apiManager.getMessagesApi(
      conversationId,
      page,
      pageSize,
      success,
      fail,
    ),
  );

  @override
  Future<ChatConversationModel> startConversation(
    ChatTargetType targetType,
    String targetId,
  ) => _request(
    (success, fail) =>
        apiManager.startConversationApi(targetType, targetId, success, fail),
  );

  Future<T> _request<T>(
    Future<void> Function(
      void Function(T) success,
      void Function(ErrorApiModel) fail,
    )
    call,
  ) async {
    late T result;
    await call((value) => result = value, (error) => throw error);
    return result;
  }
}
