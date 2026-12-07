import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/domain/usecases/chat_use_cases.dart';
import 'package:app_health/features/chat/presentation/screens/chat_screen.dart';
import 'package:app_health/features/chat/presentation/screens/conversations_screen.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:flutter/material.dart';

/// Opens the conversation with a doctor, pharmacy or hospital, creating it
/// first when needed.
Future<void> startChat(
  BuildContext context, {
  required ChatTargetType targetType,
  required String targetId,
  BaseChatRepository? repository,
}) async {
  final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
  // Blocks the screen, so a second tap can't start a second request.
  final DialogRoute<void> loading = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) =>
        const PopScope(canPop: false, child: Center(child: LoaderWidget())),
  );
  navigator.push(loading);

  final result = await StartConversationUseCase(
    repository ?? defaultChatRepository(),
  )(StartConversationParams(targetType, targetId));
  if (loading.isActive) navigator.removeRoute(loading);
  if (!context.mounted) return;

  result.fold(
    (error) => showFeedbackMessage(
      error.isMessageLocalizationKey
          ? context.translate(error.message)
          : error.message,
    ),
    (conversation) => ChatScreen.open(context, conversation),
  );
}
