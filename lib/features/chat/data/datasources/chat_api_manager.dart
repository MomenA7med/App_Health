import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/data/models/chat_page_model.dart';
import 'package:dio/dio.dart';

class ChatApiManager {
  final DioApiManager dioApiManager;

  ChatApiManager(this.dioApiManager);

  Future<void> getConversationsApi(
    int page,
    int pageSize,
    void Function(ChatPageModel<ChatConversationModel>) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _send(
      () => dioApiManager.dio.get(
        ApiUrls.chatConversations,
        queryParameters: {'page': page, 'pageSize': pageSize},
      ),
      (json) =>
          ChatPageModel.fromResponse(json, ChatConversationModel.fromJson),
      success,
      fail,
    );
  }

  Future<void> getMessagesApi(
    String conversationId,
    int page,
    int pageSize,
    void Function(ChatPageModel<ChatMessageModel>) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _send(
      () => dioApiManager.dio.get(
        ApiUrls.chatMessages(conversationId),
        queryParameters: {'page': page, 'pageSize': pageSize},
      ),
      (json) => ChatPageModel.fromResponse(json, ChatMessageModel.fromJson),
      success,
      fail,
    );
  }

  Future<void> startConversationApi(
    ChatTargetType targetType,
    String targetId,
    void Function(ChatConversationModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _send(
      () => dioApiManager.dio.post(
        ApiUrls.chatStart,
        data: {'targetType': targetType.apiValue, 'targetId': targetId},
      ),
      (json) => ChatConversationModel.fromJson(
        json['data'] as Map<String, dynamic>? ?? const {},
      ),
      success,
      fail,
    );
  }

  Future<void> _send<T>(
    Future<Response<dynamic>> Function() request,
    T Function(Map<String, dynamic>) parse,
    void Function(T) success,
    void Function(ErrorApiModel) fail,
  ) async {
    final T result;
    try {
      final response = await request();
      result = parse(response.data as Map<String, dynamic>);
    } catch (error) {
      fail(ErrorApiModel.identifyError(error: error));
      return;
    }
    success(result);
  }
}
