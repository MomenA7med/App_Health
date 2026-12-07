import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';
import 'package:app_health/features/emergency_doctors/domain/repositories/base_emergency_doctors_repository.dart';
import 'package:dartz/dartz.dart';

class GetEmergencyDoctorsUseCase
    extends
        BaseUseCase<EmergencyDoctorsResponseModel, EmergencyDoctorsSendModel> {
  final BaseEmergencyDoctorsRepository repository;

  GetEmergencyDoctorsUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, EmergencyDoctorsResponseModel>> call(
    EmergencyDoctorsSendModel params,
  ) async {
    try {
      return Right(await repository.getEmergencyDoctors(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
