import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/chat/data/datasources/chat_hub_service.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:app_health/features/chat/presentation/screens/conversations_screen.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_style.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_widgets.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class ChatScreen extends StatelessWidget {
  static const String routeName = '/chat';

  final ChatConversationModel conversation;
  final BaseChatRepository? repository;
  final BaseChatHubService? hubService;

  const ChatScreen({
    super.key,
    required this.conversation,
    this.repository,
    this.hubService,
  });

  static Future<void> open(
    BuildContext context,
    ChatConversationModel conversation,
  ) => context.push<void>(routeName, extra: conversation);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ChatBloc>(
      create: (_) => ChatBloc(
        conversationId: conversation.id,
        repository: repository ?? defaultChatRepository(),
        hubService:
            hubService ?? ChatHubService(GetIt.I<LocalStorageManager>()),
      )..add(const LoadChatEvent()),
      child: _ChatView(conversation: conversation),
    );
  }
}

class _ChatView extends StatefulWidget {
  final ChatConversationModel conversation;

  const _ChatView({required this.conversation});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> with WidgetsBindingObserver {
  final TextEditingController _controller = TextEditingController();

  /// What was sent last, so only that text is cleared on success.
  String _pending = '';

  ChatBloc get _bloc => context.read<ChatBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _bloc.add(const RefreshChatEvent());
  }

  void _send() {
    _pending = _controller.text;
    _bloc.add(SendChatMessageEvent(_pending));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        bottom: false,
        child: MultiBlocListener(
          listeners: [
            BlocListener<ChatBloc, ChatState>(
              listenWhen: (a, b) => a.sentCount != b.sentCount,
              listener: (context, state) {
                if (_controller.text == _pending) _controller.clear();
              },
            ),
            BlocListener<ChatBloc, ChatState>(
              listenWhen: (a, b) => a.sendFailures != b.sendFailures,
              listener: (context, state) => showFeedbackMessage(
                context.translate(LocalizationKeys.messageNotSent),
              ),
            ),
          ],
          child: Column(
            children: [
              ChatHeader(
                conversation: widget.conversation,
                onBack: () => context.pop(),
              ),
              Expanded(
                child: ColoredBox(
                  color: AppColors.cardBackground,
                  child: BlocBuilder<ChatBloc, ChatState>(builder: _buildBody),
                ),
              ),
              BlocBuilder<ChatBloc, ChatState>(
                builder: (context, state) => ChatComposer(
                  controller: _controller,
                  isSending:
                      state.isSending || state.status != ChatStatus.loaded,
                  onSend: _send,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ChatState state) {
    switch (state.status) {
      case ChatStatus.loading:
        return const Center(child: LoaderWidget());
      case ChatStatus.failed:
        return AppErrorWidget(
          errorMessage: state.error!.message,
          isLocalizationKey: state.error!.isMessageLocalizationKey,
          onRetry: () => _bloc.add(const LoadChatEvent()),
        );
      case ChatStatus.loaded:
        if (state.messages.isEmpty) {
          return Center(
            child: Text(
              context.translate(LocalizationKeys.noMessagesYet),
              style: chatTextStyle(14, AppColors.textBody),
            ),
          );
        }
        return _buildMessages(context, state);
    }
  }

  /// Reversed, so the newest message stays at the bottom.
  Widget _buildMessages(BuildContext context, ChatState state) {
    final messages = state.messages;
    final DateTime now = DateTime.now();

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < 200) {
          _bloc.add(const LoadOlderMessagesEvent());
        }
        return false;
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: ListView.builder(
          reverse: true,
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
          itemCount: messages.length + (state.hasOlder ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == messages.length) {
              return TextButton(
                onPressed: () => _bloc.add(const LoadOlderMessagesEvent()),
                child: Text(context.translate(LocalizationKeys.loadMore)),
              );
            }
            final int position = messages.length - 1 - index;
            final message = messages[position];
            final bool startsDay =
                position == 0 ||
                !isSameChatDay(messages[position - 1].sentAt, message.sentAt);
            return Padding(
              key: ValueKey(message.id),
              padding: EdgeInsets.only(top: 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (startsDay) ...[
                    ChatDayDivider(
                      label: chatDayLabel(context, message.sentAt, now),
                    ),
                    SizedBox(height: 16.h),
                  ],
                  ChatBubble(message: message),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
