import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';

/// Device registration for call pushes. The contract is the one proposed in
/// docs/call-push-notifications-backend.md.
class DeviceTokenApiManager {
  final DioApiManager dioApiManager;

  DeviceTokenApiManager(this.dioApiManager);

  Future<void> registerApi({
    required String token,
    required String platform,
    required String tokenType,
  }) => dioApiManager.dio.post(
    ApiUrls.devices,
    data: {'token': token, 'platform': platform, 'tokenType': tokenType},
  );

  Future<void> removeApi(String token) =>
      dioApiManager.dio.delete(ApiUrls.devices, data: {'token': token});
}
