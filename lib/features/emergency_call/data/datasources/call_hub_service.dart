import 'dart:async';

import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/flavor_config/app_config_utils.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// Receive-only connection to the `/hubs/calls` SignalR hub.
abstract class BaseCallHubService {
  Stream<CallHubEventModel> get events;

  /// Emits after an automatic reconnect, when events may have been missed.
  Stream<void> get reconnected;

  /// Throws if the hub can't be reached.
  Future<void> connect();

  Future<void> disconnect();
}

class CallHubService implements BaseCallHubService {
  final LocalStorageManager localStorageManager;

  CallHubService(this.localStorageManager);

  final StreamController<CallHubEventModel> _events =
      StreamController<CallHubEventModel>.broadcast();
  final StreamController<void> _reconnected =
      StreamController<void>.broadcast();
  HubConnection? _connection;

  @override
  Stream<CallHubEventModel> get events => _events.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  Future<void> connect() async {
    final HubConnection? current = _connection;
    if (current != null && current.state != HubConnectionState.Disconnected) {
      return;
    }

    final HubConnection connection = HubConnectionBuilder()
        .withUrl(
          '${AppConfigUtils.baseUrl}${ApiUrls.callsHub}',
          // The client sends this as ?access_token= on the WebSocket.
          options: HttpConnectionOptions(
            accessTokenFactory: () async =>
                await localStorageManager.getAccessToken() ?? '',
          ),
        )
        .withAutomaticReconnect()
        .build();

    for (final CallHubEventType type in CallHubEventType.values) {
      connection.on(type.hubMethod, (arguments) {
        final CallHubEventModel? event = CallHubEventModel.fromHubArguments(
          type,
          arguments,
        );
        if (event != null) _events.add(event);
      });
    }
    connection.onreconnected(({connectionId}) => _reconnected.add(null));

    _connection = connection;
    try {
      await connection.start();
    } catch (_) {
      _connection = null;
      rethrow;
    }
  }

  @override
  Future<void> disconnect() async {
    final HubConnection? connection = _connection;
    _connection = null;
    await connection?.stop();
  }
}
