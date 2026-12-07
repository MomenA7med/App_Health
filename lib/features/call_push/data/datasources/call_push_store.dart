import 'dart:convert';

import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CallRingerLabels {
  final String accept;
  final String decline;
  final String subtitle;

  const CallRingerLabels({
    required this.accept,
    required this.decline,
    required this.subtitle,
  });
}

/// What the app and the background push isolate share.
class CallPushStore {
  final LocalStorageManager localStorageManager;

  CallPushStore(this.localStorageManager);

  static const String _dismissedKey = 'call_push_dismissed_calls';
  static const String _baseUrlKey = 'call_push_base_url';
  static const String _deviceTokenKey = 'call_push_device_token';
  static const int _rememberedCalls = 20;

  Future<SharedPreferences> _prefs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    // The other isolate may have written since this one last read.
    await prefs.reload();
    return prefs;
  }

  Future<bool> isDismissed(String callId) async {
    final List<String> ids =
        (await _prefs()).getStringList(_dismissedKey) ?? const [];
    return ids.contains(callId.toLowerCase());
  }

  Future<void> markDismissed(String callId) async {
    final SharedPreferences prefs = await _prefs();
    final List<String> ids = [
      ...?prefs.getStringList(_dismissedKey),
      callId.toLowerCase(),
    ];
    if (ids.length > _rememberedCalls) {
      ids.removeRange(0, ids.length - _rememberedCalls);
    }
    await prefs.setStringList(_dismissedKey, ids);
  }

  Future<void> setBaseUrl(String baseUrl) async =>
      (await _prefs()).setString(_baseUrlKey, baseUrl);

  Future<String?> baseUrl() async => (await _prefs()).getString(_baseUrlKey);

  /// The token registered with the backend, kept to remove it on logout.
  Future<void> setDeviceToken(String? token) async {
    final SharedPreferences prefs = await _prefs();
    token == null
        ? await prefs.remove(_deviceTokenKey)
        : await prefs.setString(_deviceTokenKey, token);
  }

  Future<String?> deviceToken() async =>
      (await _prefs()).getString(_deviceTokenKey);

  /// Only a logged-in doctor may be rung.
  Future<bool> isDoctorSignedIn() async =>
      await localStorageManager.isLoggedIn() &&
      await localStorageManager.isDoctor();

  /// Read from the locale files, as there is no widget tree in the background.
  Future<CallRingerLabels> labels() async {
    final String language =
        (await localStorageManager.getLocale())?.startsWith('en') == true
        ? 'en'
        : 'ar';
    Map<String, dynamic> strings = const {};
    try {
      strings =
          jsonDecode(await rootBundle.loadString('locale/$language.json'))
              as Map<String, dynamic>;
    } catch (_) {
      // The fallbacks below are used.
    }
    String read(String key, String fallback) =>
        strings[key]?.toString() ?? fallback;
    return CallRingerLabels(
      accept: read(LocalizationKeys.acceptCall, 'Accept'),
      decline: read(LocalizationKeys.rejectCall, 'Decline'),
      subtitle: read(LocalizationKeys.incomingCallTitle, 'Incoming call'),
    );
  }
}
