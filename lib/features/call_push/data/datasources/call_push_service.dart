import 'dart:async';
import 'dart:io';

import 'package:app_health/features/call_push/data/datasources/call_push_background.dart';
import 'package:app_health/features/call_push/data/datasources/call_push_store.dart';
import 'package:app_health/features/call_push/data/datasources/call_ringer.dart';
import 'package:app_health/features/call_push/data/datasources/device_token_api_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';

/// Connects pushes to the call screen and registers this device.
///
/// Android receives calls through FCM. iOS receives them through VoIP pushes,
/// which AppDelegate.swift turns into the CallKit screen.
class CallPushService {
  final CallPushStore store;
  final BaseCallRinger ringer;
  final DeviceTokenApiManager apiManager;

  CallPushService({
    required this.store,
    required this.ringer,
    required this.apiManager,
  });

  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _hasFirebase = false;
  bool _isRegistering = false;

  /// Call once at startup. [firebaseOptions] is null for a flavor without a
  /// Firebase project, which then rings only while the app is open.
  Future<void> start({
    required String baseUrl,
    FirebaseOptions? firebaseOptions,
  }) async {
    await store.setBaseUrl(baseUrl);
    _subscriptions.add(
      ringer.events.listen((event) {
        if (event.action == CallRingerAction.declined) {
          unawaited(rejectDeclinedCall(store, event.callId));
        }
      }),
    );
    if (Platform.isIOS) {
      _subscriptions.add(
        FlutterCallkitIncoming.onEvent.listen((event) {
          if (event?.event == Event.actionDidUpdateDevicePushTokenVoip) {
            unawaited(registerDevice());
          }
        }),
      );
    }
    if (firebaseOptions == null || !Platform.isAndroid) return;
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      _hasFirebase = true;
      FirebaseMessaging.onBackgroundMessage(callPushBackgroundHandler);
      _subscriptions
        ..add(
          FirebaseMessaging.onMessage.listen(
            (message) => unawaited(
              handleCallPush(message.data, store: store, ringer: ringer),
            ),
          ),
        )
        ..add(
          FirebaseMessaging.instance.onTokenRefresh.listen(
            (_) => unawaited(registerDevice()),
          ),
        );
    } catch (error) {
      debugPrint('Call push is unavailable: $error');
    }
  }

  /// Registers this device for the signed-in doctor. Safe to repeat.
  Future<void> registerDevice() async {
    if (_isRegistering) return;
    _isRegistering = true;
    try {
      if (!await store.isDoctorSignedIn()) return;
      final String? token = await _readToken();
      if (token == null || token.isEmpty) return;
      // Shown in debug builds, for sending a test push.
      if (kDebugMode) debugPrint('Call push device token: $token');
      await apiManager.registerApi(
        token: token,
        platform: Platform.isIOS ? 'iOS' : 'Android',
        tokenType: Platform.isIOS ? 'ApnsVoip' : 'Fcm',
      );
      await store.setDeviceToken(token);
    } catch (error) {
      // Retried the next time the doctor's screen opens.
      debugPrint('Call push registration failed: $error');
    } finally {
      _isRegistering = false;
    }
  }

  /// Call before logout, while the access token is still there.
  Future<void> unregisterDevice() async {
    try {
      final String? token = await store.deviceToken();
      if (token != null) {
        await apiManager.removeApi(token).timeout(const Duration(seconds: 5));
      }
    } catch (error) {
      debugPrint('Call push removal failed: $error');
    }
    await store.setDeviceToken(null);
    if (!_hasFirebase) return;
    try {
      // The old token stops working even if the backend kept it.
      await FirebaseMessaging.instance.deleteToken().timeout(
        const Duration(seconds: 5),
      );
    } catch (error) {
      debugPrint('Call push token reset failed: $error');
    }
  }

  Future<String?> _readToken() async {
    if (Platform.isIOS) {
      return await FlutterCallkitIncoming.getDevicePushTokenVoIP() as String?;
    }
    return _hasFirebase ? FirebaseMessaging.instance.getToken() : null;
  }
}
