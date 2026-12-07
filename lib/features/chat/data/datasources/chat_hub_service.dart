import 'dart:async';

import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/flavor_config/app_config_utils.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// Names used on `/hubs/chat`.
///
/// Swagger doesn't describe the hub, so these are NOT confirmed by the
/// backend yet. This is the only place to change them.
abstract final class ChatHubContract {
  /// Server to client: a message was added to a conversation.
  static const receiveMessage = 'ReceiveMessage';

  /// Client to server.
  static const sendMessage = 'SendMessage';

  static Map<String, Object> sendArguments(
    String conversationId,
    String content,
  ) => {
    'conversationId': conversationId,
    'content': content,
    'messageType': 'Text',
  };
}

abstract class BaseChatHubService {
  /// Emits the conversation id of each incoming message, or null when the
  /// payload doesn't say. Messages are then re-read from the REST API.
  Stream<String?> get messageReceived;

  /// Emits after an automatic reconnect, when events may have been missed.
  Stream<void> get reconnected;

  /// Throws if the hub can't be reached.
  Future<void> connect();

  /// Throws if the message wasn't accepted.
  Future<void> sendText(String conversationId, String content);

  Future<void> disconnect();
}

class ChatHubService implements BaseChatHubService {
  final LocalStorageManager localStorageManager;

  ChatHubService(this.localStorageManager);

  final StreamController<String?> _received =
      StreamController<String?>.broadcast();
  final StreamController<void> _reconnected =
      StreamController<void>.broadcast();
  HubConnection? _connection;
  Future<void>? _starting;

  @override
  Stream<String?> get messageReceived => _received.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  Future<void> connect() {
    final HubConnection? current = _connection;
    if (current != null && current.state != HubConnectionState.Disconnected) {
      return _starting ?? Future<void>.value();
    }

    final HubConnection connection = HubConnectionBuilder()
        .withUrl(
          '${AppConfigUtils.baseUrl}${ApiUrls.chatHub}',
          // The client sends this as ?access_token= on the WebSocket.
          options: HttpConnectionOptions(
            accessTokenFactory: () async =>
                await localStorageManager.getAccessToken() ?? '',
          ),
        )
        .withAutomaticReconnect()
        .build();

    connection.on(ChatHubContract.receiveMessage, (arguments) {
      final Object? payload = arguments?.firstOrNull;
      final Object? id = payload is Map ? payload['conversationId'] : null;
      _received.add(id is String ? id : null);
    });
    connection.onreconnected(({connectionId}) => _reconnected.add(null));

    _connection = connection;
    return _starting = _start(connection);
  }

  Future<void> _start(HubConnection connection) async {
    try {
      await connection.start();
    } catch (_) {
      _connection = null;
      rethrow;
    } finally {
      _starting = null;
    }
  }

  @override
  Future<void> sendText(String conversationId, String content) async {
    await connect();
    await _connection!.invoke(
      ChatHubContract.sendMessage,
      args: [ChatHubContract.sendArguments(conversationId, content)],
    );
  }

  @override
  Future<void> disconnect() async {
    final HubConnection? connection = _connection;
    _connection = null;
    await connection?.stop();
  }
}
