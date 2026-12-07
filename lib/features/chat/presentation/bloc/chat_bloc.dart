import 'dart:async';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/chat/data/datasources/chat_hub_service.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/domain/usecases/chat_use_cases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final String conversationId;
  final GetMessagesUseCase _getMessages;
  final BaseChatHubService hubService;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _loadingOlder = false;

  ChatBloc({
    required this.conversationId,
    required BaseChatRepository repository,
    required this.hubService,
  }) : _getMessages = GetMessagesUseCase(repository),
       super(const ChatState()) {
    on<LoadChatEvent>(_load);
    on<RefreshChatEvent>(_refresh);
    on<LoadOlderMessagesEvent>(_loadOlder);
    on<SendChatMessageEvent>(_send);
    _subscriptions
      ..add(
        hubService.messageReceived.listen((id) {
          if (id == null || id == conversationId) add(const RefreshChatEvent());
        }),
      )
      ..add(
        hubService.reconnected.listen((_) => add(const RefreshChatEvent())),
      );
    hubService.connect().catchError((_) {});
  }

  Future<void> _load(LoadChatEvent event, Emitter<ChatState> emit) async {
    emit(state.copyWith(status: ChatStatus.loading));
    final result = await _getMessages(GetMessagesParams(conversationId, 1));
    result.fold(
      (error) => emit(state.copyWith(status: ChatStatus.failed, error: error)),
      (page) => emit(
        state.copyWith(
          status: ChatStatus.loaded,
          messages: _merge(const [], page.items),
          hasOlder: page.hasNext,
        ),
      ),
    );
  }

  /// Merges the newest page into what is shown. Keeps older pages.
  Future<void> _refresh(RefreshChatEvent event, Emitter<ChatState> emit) async {
    if (state.status != ChatStatus.loaded) return;
    await _fetchLatest(emit);
  }

  Future<void> _fetchLatest(Emitter<ChatState> emit) async {
    final result = await _getMessages(GetMessagesParams(conversationId, 1));
    result.fold(
      (_) {},
      (page) =>
          emit(state.copyWith(messages: _merge(state.messages, page.items))),
    );
  }

  Future<void> _loadOlder(
    LoadOlderMessagesEvent event,
    Emitter<ChatState> emit,
  ) async {
    if (_loadingOlder || !state.hasOlder) return;
    _loadingOlder = true;
    final int next = state.olderPage + 1;
    final result = await _getMessages(GetMessagesParams(conversationId, next));
    _loadingOlder = false;
    result.fold(
      (_) {},
      (page) => emit(
        state.copyWith(
          messages: _merge(state.messages, page.items),
          olderPage: next,
          hasOlder: page.hasNext,
        ),
      ),
    );
  }

  Future<void> _send(
    SendChatMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final String text = event.text.trim();
    if (text.isEmpty || state.isSending) return;
    emit(state.copyWith(isSending: true));
    try {
      await hubService.sendText(conversationId, text);
    } catch (_) {
      emit(
        state.copyWith(isSending: false, sendFailures: state.sendFailures + 1),
      );
      return;
    }
    emit(state.copyWith(isSending: false, sentCount: state.sentCount + 1));
    await _fetchLatest(emit);
  }

  /// Unique by id, oldest first. Incoming copies replace older ones.
  static List<ChatMessageModel> _merge(
    List<ChatMessageModel> current,
    List<ChatMessageModel> incoming,
  ) {
    final Map<String, ChatMessageModel> byId = {
      for (final m in current) m.id: m,
      for (final m in incoming) m.id: m,
    };
    return byId.values.toList()..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  @override
  Future<void> close() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    unawaited(hubService.disconnect().catchError((_) {}));
    return super.close();
  }
}
