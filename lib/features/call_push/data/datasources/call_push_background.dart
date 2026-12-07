import 'dart:async';

import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/features/call_push/data/datasources/call_push_store.dart';
import 'package:app_health/features/call_push/data/datasources/call_ringer.dart';
import 'package:app_health/features/call_push/data/models/call_push_model.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

/// Runs in its own isolate when a push arrives and the app isn't in front.
@pragma('vm:entry-point')
Future<void> callPushBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  final CallPushStore store = CallPushStore(LocalStorageManager());
  final CallKitRinger ringer = CallKitRinger(store);
  // A decline while the app is closed has nowhere else to be heard.
  _declineSubscription ??= ringer.events.listen((event) {
    if (event.action == CallRingerAction.declined) {
      unawaited(rejectDeclinedCall(store, event.callId));
    }
  });
  await handleCallPush(message.data, store: store, ringer: ringer);
}

StreamSubscription<CallRingerEvent>? _declineSubscription;

/// Rings or stops ringing for a push. Shared with the foreground listener.
Future<void> handleCallPush(
  Map<String, dynamic> data, {
  required CallPushStore store,
  required BaseCallRinger ringer,
  DateTime? now,
}) async {
  final CallPushModel? push = CallPushModel.fromData(data);
  if (push == null) return;
  switch (push.type) {
    case CallPushType.incomingCall:
      if (push.isExpired(now ?? DateTime.now())) return;
      if (!await store.isDoctorSignedIn()) return;
      await ringer.show(callId: push.callId, callerName: push.patientName);
    case CallPushType.callCancelled:
    case CallPushType.callMissed:
      await ringer.dismiss(push.callId);
  }
}

/// Tells the server about a decline. It refuses calls that are not Pending,
/// so a late or repeated request does no harm.
Future<void> rejectDeclinedCall(CallPushStore store, String callId) async {
  final String? baseUrl = await store.baseUrl();
  final String? accessToken = await store.localStorageManager.getAccessToken();
  if (baseUrl == null || accessToken == null) return;
  try {
    await Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        headers: {'Authorization': 'Bearer $accessToken'},
      ),
    ).post(ApiUrls.callReject(callId));
  } on DioException {
    // The call turns Missed on the server if this never arrives.
  }
}
