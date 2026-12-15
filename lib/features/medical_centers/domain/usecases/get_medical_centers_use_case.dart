import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/domain/entities/medical_centers_ui_response.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';

class GetMedicalCentersUseCase
    extends BaseUseCase<MedicalCentersUiResponse, MedicalCenterListSendModel> {
  final BaseMedicalCentersRepository repository;

  GetMedicalCentersUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, MedicalCentersUiResponse>> call(
    MedicalCenterListSendModel params,
  ) async {
    try {
      return Right(
        MedicalCentersUiResponse.fromApiModel(
          await repository.getMedicalCentersApi(params),
        ),
      );
    } catch (e) {
      return Left(
        e is ErrorApiModel ? e : ErrorApiModel.identifyError(error: e),
      );
    }
  }
}
