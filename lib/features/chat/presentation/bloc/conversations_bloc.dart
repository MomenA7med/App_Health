import 'dart:async';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/chat/data/datasources/chat_hub_service.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/domain/usecases/chat_use_cases.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'conversations_event.dart';
part 'conversations_state.dart';

class ConversationsBloc extends Bloc<ConversationsEvent, ConversationsState> {
  final GetConversationsUseCase _getConversations;
  final BaseChatHubService hubService;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _loadingMore = false;

  /// Bumped by every reload, so a late "load more" result is dropped.
  int _generation = 0;

  ConversationsBloc({
    required BaseChatRepository repository,
    required this.hubService,
  }) : _getConversations = GetConversationsUseCase(repository),
       super(const ConversationsState()) {
    on<LoadConversationsEvent>(_load);
    on<LoadMoreConversationsEvent>(_loadMore);
    on<ChangeConversationsFilterEvent>(
      (event, emit) => emit(state.copyWith(unreadOnly: event.unreadOnly)),
    );
    _subscriptions
      ..add(
        hubService.messageReceived.listen(
          (_) => add(const LoadConversationsEvent()),
        ),
      )
      ..add(
        hubService.reconnected.listen(
          (_) => add(const LoadConversationsEvent()),
        ),
      );
    // The list still works over REST without live updates.
    hubService.connect().catchError((_) {});
  }

  /// First load, and silent refresh afterwards.
  Future<void> _load(
    LoadConversationsEvent event,
    Emitter<ConversationsState> emit,
  ) async {
    final int generation = ++_generation;
    if (state.status != ConversationsStatus.loaded) {
      emit(state.copyWith(status: ConversationsStatus.loading));
    }
    final result = await _getConversations(1);
    if (generation != _generation) return;
    result.fold(
      (error) {
        // A failed refresh keeps what is already on screen.
        if (state.status == ConversationsStatus.loaded) return;
        emit(state.copyWith(status: ConversationsStatus.failed, error: error));
      },
      (page) => emit(
        state.copyWith(
          status: ConversationsStatus.loaded,
          conversations: page.items,
          page: 1,
          hasNext: page.hasNext,
        ),
      ),
    );
  }

  Future<void> _loadMore(
    LoadMoreConversationsEvent event,
    Emitter<ConversationsState> emit,
  ) async {
    if (_loadingMore || !state.hasNext) return;
    _loadingMore = true;
    final int generation = _generation;
    final result = await _getConversations(state.page + 1);
    _loadingMore = false;
    if (generation != _generation) return;
    result.fold((_) {}, (page) {
      final Set<String> known = {for (final c in state.conversations) c.id};
      emit(
        state.copyWith(
          conversations: [
            ...state.conversations,
            ...page.items.where((c) => !known.contains(c.id)),
          ],
          page: state.page + 1,
          hasNext: page.hasNext,
        ),
      );
    });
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
