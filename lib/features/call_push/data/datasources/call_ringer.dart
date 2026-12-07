import 'dart:async';
import 'dart:io';

import 'package:app_health/features/call_push/data/datasources/call_push_store.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

enum CallRingerAction {
  /// The doctor accepted on the system call screen.
  accepted,

  /// The doctor declined on the system call screen.
  declined,

  /// The doctor hung up from the system call controls (iOS).
  ended,
}

class CallRingerEvent {
  final CallRingerAction action;
  final String callId;

  const CallRingerEvent(this.action, this.callId);
}

/// The system incoming-call screen: ringtone, accept and decline.
abstract class BaseCallRinger {
  Stream<CallRingerEvent> get events;

  /// The call accepted before the app was listening, if any.
  Future<String?> acceptedCallId();

  Future<void> show({required String callId, required String callerName});

  /// The call was answered inside the app or on the system screen.
  Future<void> answered(String callId);

  /// The consultation is connected.
  Future<void> connected(String callId);

  /// Removes the call screen without reporting a decline.
  Future<void> dismiss(String callId);

  Future<void> requestPermissions();
}

class CallKitRinger implements BaseCallRinger {
  final CallPushStore store;

  CallKitRinger(this.store);

  /// The backend marks a call Missed after about this long.
  static const Duration ringDuration = Duration(seconds: 60);

  @override
  Stream<CallRingerEvent> get events => FlutterCallkitIncoming.onEvent
      .asyncMap(_toRingerEvent)
      .where((event) => event != null)
      .cast<CallRingerEvent>();

  Future<CallRingerEvent?> _toRingerEvent(CallEvent? event) async {
    if (event == null) return null;
    final CallRingerAction? action = switch (event.event) {
      Event.actionCallAccept => CallRingerAction.accepted,
      Event.actionCallDecline => CallRingerAction.declined,
      Event.actionCallEnded => CallRingerAction.ended,
      _ => null,
    };
    if (action == null) return null;
    final Object? body = event.body;
    final String callId = body is Map ? body['id']?.toString() ?? '' : '';
    if (callId.isEmpty) return null;
    // Our own dismiss() also makes the plugin report a decline or an end.
    if (action != CallRingerAction.accepted &&
        await store.isDismissed(callId)) {
      return null;
    }
    return CallRingerEvent(action, callId.toLowerCase());
  }

  @override
  Future<String?> acceptedCallId() async {
    for (final Map<dynamic, dynamic> call in await _activeCalls()) {
      final bool isAccepted =
          call['isAccepted'] == true || call['accepted'] == true;
      if (isAccepted) return call['id']?.toString().toLowerCase();
    }
    return null;
  }

  @override
  Future<void> show({
    required String callId,
    required String callerName,
  }) async {
    // The same call arrives both as a push and from the hub.
    if (await _isShown(callId) || await store.isDismissed(callId)) return;
    final CallRingerLabels labels = await store.labels();
    await FlutterCallkitIncoming.showCallkitIncoming(
      CallKitParams(
        id: callId,
        nameCaller: callerName,
        appName: 'VIA',
        handle: labels.subtitle,
        // 1 is a video call.
        type: 1,
        duration: ringDuration.inMilliseconds,
        textAccept: labels.accept,
        textDecline: labels.decline,
        extra: {'callId': callId},
        missedCallNotification: const NotificationParams(
          showNotification: false,
        ),
        android: const AndroidParams(
          isCustomNotification: true,
          isShowLogo: false,
          ringtonePath: 'system_ringtone_default',
          isShowFullLockedScreen: true,
        ),
        ios: const IOSParams(
          supportsVideo: true,
          supportsDTMF: false,
          supportsHolding: false,
          supportsGrouping: false,
          supportsUngrouping: false,
        ),
      ),
    );
  }

  @override
  Future<void> answered(String callId) async {
    // iOS keeps a CallKit call that was accepted there for the length of the
    // consultation. One answered inside the app must stop ringing.
    if (Platform.isIOS && await acceptedCallId() == callId.toLowerCase()) {
      return;
    }
    await dismiss(callId);
  }

  @override
  Future<void> connected(String callId) async {
    if (Platform.isIOS && await _isShown(callId)) {
      await FlutterCallkitIncoming.setCallConnected(callId);
    }
  }

  @override
  Future<void> dismiss(String callId) async {
    await store.markDismissed(callId);
    if (await _isShown(callId)) await FlutterCallkitIncoming.endCall(callId);
  }

  @override
  Future<void> requestPermissions() async {
    if (!Platform.isAndroid) return;
    await FlutterCallkitIncoming.requestNotificationPermission({});
    // Android 14+ needs this to ring full screen on a locked phone.
    if (await FlutterCallkitIncoming.canUseFullScreenIntent() == false) {
      await FlutterCallkitIncoming.requestFullIntentPermission();
    }
  }

  Future<bool> _isShown(String callId) async {
    final String id = callId.toLowerCase();
    return (await _activeCalls()).any(
      (call) => call['id']?.toString().toLowerCase() == id,
    );
  }

  Future<List<Map<dynamic, dynamic>>> _activeCalls() async {
    final Object? calls = await FlutterCallkitIncoming.activeCalls();
    return calls is List ? calls.whereType<Map>().toList() : const [];
  }
}
