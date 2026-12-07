import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/data/models/chat_page_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:dartz/dartz.dart';

Future<Either<ErrorApiModel, T>> _guard<T>(Future<T> Function() run) async {
  try {
    return Right(await run());
  } catch (error) {
    return Left(
      error is ErrorApiModel
          ? error
          : ErrorApiModel.identifyError(error: error),
    );
  }
}

class GetConversationsUseCase
    extends BaseUseCase<ChatPageModel<ChatConversationModel>, int> {
  final BaseChatRepository repository;

  GetConversationsUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, ChatPageModel<ChatConversationModel>>> call(
    int page,
  ) => _guard(() => repository.getConversations(page: page));
}

class GetMessagesParams {
  final String conversationId;
  final int page;

  const GetMessagesParams(this.conversationId, this.page);
}

class GetMessagesUseCase
    extends BaseUseCase<ChatPageModel<ChatMessageModel>, GetMessagesParams> {
  final BaseChatRepository repository;

  GetMessagesUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, ChatPageModel<ChatMessageModel>>> call(
    GetMessagesParams params,
  ) => _guard(
    () => repository.getMessages(params.conversationId, page: params.page),
  );
}

class StartConversationParams {
  final ChatTargetType targetType;
  final String targetId;

  const StartConversationParams(this.targetType, this.targetId);
}

class StartConversationUseCase
    extends BaseUseCase<ChatConversationModel, StartConversationParams> {
  final BaseChatRepository repository;

  StartConversationUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, ChatConversationModel>> call(
    StartConversationParams params,
  ) => _guard(
    () => repository.startConversation(params.targetType, params.targetId),
  );
}
