import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';

class EmergencyDoctorsApiManager {
  final DioApiManager dioApiManager;

  EmergencyDoctorsApiManager(this.dioApiManager);

  Future<void> getEmergencyDoctorsApi(
    EmergencyDoctorsSendModel sendModel,
    void Function(EmergencyDoctorsResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.emergencyDoctors, queryParameters: sendModel.toMap())
        .then((response) {
          success(
            EmergencyDoctorsResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }
}
