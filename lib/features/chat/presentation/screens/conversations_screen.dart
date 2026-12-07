import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/chat/data/datasources/chat_api_manager.dart';
import 'package:app_health/features/chat/data/datasources/chat_hub_service.dart';
import 'package:app_health/features/chat/data/repository/chat_repository.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/presentation/bloc/conversations_bloc.dart';
import 'package:app_health/features/chat/presentation/screens/chat_screen.dart';
import 'package:app_health/features/chat/presentation/widgets/chat_style.dart';
import 'package:app_health/features/chat/presentation/widgets/conversation_row.dart';
import 'package:app_health/features/chat/presentation/widgets/conversations_widgets.dart';
import 'package:app_health/features/medical_specialties/presentation/screen/medical_specialties_screen.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

BaseChatRepository defaultChatRepository() =>
    ChatRepository(ChatApiManager(GetIt.I<DioApiManager>()));

class ConversationsScreen extends StatelessWidget {
  static const String routeName = '/messages';

  /// Only patients can start a conversation from the empty state.
  final bool canStartConversation;
  final BaseChatRepository? repository;
  final BaseChatHubService? hubService;

  const ConversationsScreen({
    super.key,
    this.canStartConversation = true,
    this.repository,
    this.hubService,
  });

  static void open(BuildContext context, {bool canStartConversation = true}) {
    context.push(routeName, extra: canStartConversation);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ConversationsBloc>(
      create: (_) => ConversationsBloc(
        repository: repository ?? defaultChatRepository(),
        hubService:
            hubService ?? ChatHubService(GetIt.I<LocalStorageManager>()),
      )..add(const LoadConversationsEvent()),
      child: _ConversationsView(canStartConversation: canStartConversation),
    );
  }
}

class _ConversationsView extends StatefulWidget {
  final bool canStartConversation;

  const _ConversationsView({required this.canStartConversation});

  @override
  State<_ConversationsView> createState() => _ConversationsViewState();
}

class _ConversationsViewState extends State<_ConversationsView>
    with WidgetsBindingObserver {
  ConversationsBloc get _bloc => context.read<ConversationsBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _bloc.add(const LoadConversationsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            ConversationsHeader(onBack: () => context.pop()),
            Expanded(
              child: BlocBuilder<ConversationsBloc, ConversationsState>(
                builder: _buildBody,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ConversationsState state) {
    switch (state.status) {
      case ConversationsStatus.loading:
        return const Center(child: LoaderWidget());
      case ConversationsStatus.failed:
        return AppErrorWidget(
          errorMessage: state.error!.message,
          isLocalizationKey: state.error!.isMessageLocalizationKey,
          onRetry: () => _bloc.add(const LoadConversationsEvent()),
        );
      case ConversationsStatus.loaded:
        return _buildList(context, state);
    }
  }

  Widget _buildList(BuildContext context, ConversationsState state) {
    final visible = state.visible;
    final DateTime now = DateTime.now();

    return RefreshIndicator(
      onRefresh: () async {
        _bloc.add(const LoadConversationsEvent());
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification.metrics.extentAfter < 200) {
            _bloc.add(const LoadMoreConversationsEvent());
          }
          return false;
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(20.r),
          children: [
            ConversationsFilters(
              unreadOnly: state.unreadOnly,
              onChanged: (value) =>
                  _bloc.add(ChangeConversationsFilterEvent(value)),
            ),
            SizedBox(height: 12.h),
            if (state.conversations.isEmpty)
              EmptyConversationsView(
                titleKey: LocalizationKeys.noConversationsTitle,
                onStart: widget.canStartConversation
                    ? () => MedicalSpecialtiesScreen.open(context: context)
                    : null,
              )
            else if (visible.isEmpty)
              EmptyConversationsView(
                titleKey: LocalizationKeys.noUnreadConversations,
                showDescription: false,
              )
            else ...[
              if (state.unreadOnly) ...[
                Text(
                  '${context.translate(LocalizationKeys.unreadConversations)}'
                  ': ${visible.length}',
                  style: chatTextStyle(11, AppColors.chatMutedText),
                ),
                SizedBox(height: 12.h),
              ],
              for (final conversation in visible)
                Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: ConversationRow(
                    key: ValueKey(conversation.id),
                    conversation: conversation,
                    now: now,
                    onTap: () async {
                      await ChatScreen.open(context, conversation);
                      // Unread counts and previews changed while inside.
                      if (mounted) _bloc.add(const LoadConversationsEvent());
                    },
                  ),
                ),
            ],
            // Short lists can't be scrolled to ask for the next page.
            if (state.hasNext)
              TextButton(
                onPressed: () => _bloc.add(const LoadMoreConversationsEvent()),
                child: Text(context.translate(LocalizationKeys.loadMore)),
              ),
          ],
        ),
      ),
    );
  }
}
