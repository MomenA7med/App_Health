import 'package:permission_handler/permission_handler.dart';

/// Asks for camera and microphone. Returns true only if both are granted.
Future<bool> requestCallPermissions() async {
  final Map<Permission, PermissionStatus> statuses = await [
    Permission.camera,
    Permission.microphone,
  ].request();
  return statuses.values.every((status) => status.isGranted);
}

Future<void> openCallPermissionSettings() => openAppSettings();
