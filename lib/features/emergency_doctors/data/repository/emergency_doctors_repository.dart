import 'package:app_health/features/emergency_doctors/data/datasources/emergency_doctors_api_manager.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';
import 'package:app_health/features/emergency_doctors/domain/repositories/base_emergency_doctors_repository.dart';

class EmergencyDoctorsRepository implements BaseEmergencyDoctorsRepository {
  final EmergencyDoctorsApiManager apiManager;

  EmergencyDoctorsRepository(this.apiManager);

  @override
  Future<EmergencyDoctorsResponseModel> getEmergencyDoctors(
    EmergencyDoctorsSendModel sendModel,
  ) async {
    late EmergencyDoctorsResponseModel responseModel;
    await apiManager.getEmergencyDoctorsApi(
      sendModel,
      (response) {
        responseModel = response;
      },
      (errorApiModel) {
        throw errorApiModel;
      },
    );
    return responseModel;
  }
}
