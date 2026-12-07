import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';

abstract class BaseEmergencyDoctorsRepository {
  Future<EmergencyDoctorsResponseModel> getEmergencyDoctors(
    EmergencyDoctorsSendModel sendModel,
  );
}
