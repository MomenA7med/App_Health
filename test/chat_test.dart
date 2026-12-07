import 'dart:async';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/chat/data/datasources/chat_hub_service.dart';
import 'package:app_health/features/chat/data/models/chat_conversation_model.dart';
import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/data/models/chat_message_model.dart';
import 'package:app_health/features/chat/data/models/chat_page_model.dart';
import 'package:app_health/features/chat/domain/repositories/base_chat_repository.dart';
import 'package:app_health/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:app_health/features/chat/presentation/screens/chat_screen.dart';
import 'package:app_health/features/chat/presentation/screens/conversations_screen.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'doctor_details_widget_test.dart' show wrapWithMaterial;
import 'emergency_doctor_profile_test.dart' show usePhoneScreen;

ChatMessageModel message(String id, int minute, {bool mine = false}) =>
    ChatMessageModel(
      id: id,
      conversationId: 'c1',
      isMine: mine,
      content: 'text $id',
      sentAt: DateTime(2026, 11, 28, 10, minute),
    );

class FakeChatRepository implements BaseChatRepository {
  List<ChatConversationModel> conversations = const [
    ChatConversationModel(id: 'c1', counterpartyName: 'Dr A', unreadCount: 2),
    ChatConversationModel(id: 'c2', counterpartyName: 'Dr B'),
  ];
  List<ChatMessageModel> messages = [message('b', 2), message('a', 1)];
  ErrorApiModel? error;

  @override
  Future<ChatPageModel<ChatConversationModel>> getConversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    if (error != null) throw error!;
    return ChatPageModel(
      items: conversations,
      totalCount: conversations.length,
    );
  }

  @override
  Future<ChatPageModel<ChatMessageModel>> getMessages(
    String conversationId, {
    int page = 1,
    int pageSize = 30,
  }) async =>
      ChatPageModel(items: List.of(messages), totalCount: messages.length);

  @override
  Future<ChatConversationModel> startConversation(
    ChatTargetType targetType,
    String targetId,
  ) async => conversations.first;
}

class FakeChatHub implements BaseChatHubService {
  final received = StreamController<String?>.broadcast();
  final sent = <String>[];
  bool failSend = false;

  @override
  Stream<String?> get messageReceived => received.stream;

  @override
  Stream<void> get reconnected => const Stream.empty();

  @override
  Future<void> connect() async {}

  @override
  Future<void> sendText(String conversationId, String content) async {
    if (failSend) throw Exception('offline');
    sent.add(content);
  }

  @override
  Future<void> disconnect() async {}
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('parses a conversation and its page', () {
    final page = ChatPageModel.fromResponse({
      'data': {
        'items': [
          {
            'id': 'c1',
            'targetType': 'Pharmacy',
            'counterpartyName': 'P',
            'logoUrl': null,
            'avatarUrl': 'https://x/a.png',
            'lastMessageType': 'Text',
            'lastMessageAtUtc': '2026-11-28T12:00:00Z',
            'unreadCount': '3',
          },
        ],
        'page': 1,
        'pageSize': '1',
        'totalCount': 2,
      },
    }, ChatConversationModel.fromJson);

    final conversation = page.items.single;
    expect(conversation.targetType, ChatTargetType.pharmacy);
    expect(conversation.unreadCount, 3);
    expect(conversation.imageUrl, 'https://x/a.png');
    expect(conversation.lastMessageAt!.toUtc().hour, 12);
    expect(page.hasNext, isTrue);
  });

  test('chat bloc orders, receives and sends messages', () async {
    final repository = FakeChatRepository();
    final hub = FakeChatHub();
    final bloc = ChatBloc(
      conversationId: 'c1',
      repository: repository,
      hubService: hub,
    )..add(const LoadChatEvent());
    await settle();
    expect(bloc.state.messages.map((m) => m.id), ['a', 'b']);

    repository.messages = [message('c', 3), ...repository.messages];
    hub.received.add('other');
    await settle();
    expect(bloc.state.messages.length, 2);
    hub.received.add('c1');
    await settle();
    expect(bloc.state.messages.map((m) => m.id), ['a', 'b', 'c']);

    bloc.add(const SendChatMessageEvent('  hi  '));
    await settle();
    expect(hub.sent, ['hi']);
    expect(bloc.state.sentCount, 1);

    hub.failSend = true;
    bloc.add(const SendChatMessageEvent('again'));
    await settle();
    expect(bloc.state.sendFailures, 1);
    expect(bloc.state.isSending, isFalse);
    await bloc.close();
  });

  testWidgets('list filters unread conversations', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      wrapWithMaterial(
        ConversationsScreen(
          repository: FakeChatRepository(),
          hubService: FakeChatHub(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dr A'), findsOneWidget);
    expect(find.text('Dr B'), findsOneWidget);

    await tester.tap(find.text(LocalizationKeys.unreadFilter));
    await tester.pumpAndSettle();
    expect(find.text('Dr A'), findsOneWidget);
    expect(find.text('Dr B'), findsNothing);
  });

  testWidgets('empty list offers to start a conversation', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      wrapWithMaterial(
        ConversationsScreen(
          repository: FakeChatRepository()..conversations = const [],
          hubService: FakeChatHub(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(LocalizationKeys.startConversation), findsOneWidget);
  });

  testWidgets('chat sends typed text and keeps it when sending fails', (
    tester,
  ) async {
    usePhoneScreen(tester);
    final hub = FakeChatHub();
    final repository = FakeChatRepository();
    await tester.pumpWidget(
      wrapWithMaterial(
        ChatScreen(
          conversation: repository.conversations.first,
          repository: repository,
          hubService: hub,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('text a'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'hello');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(hub.sent, ['hello']);
    expect(find.text('hello'), findsNothing);
  });
}
