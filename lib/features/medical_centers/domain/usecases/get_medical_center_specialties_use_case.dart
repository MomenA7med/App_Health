import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';

class GetMedicalCenterSpecialtiesUseCase
    extends BaseUseCase<MedicalCenterSpecialtiesResponseModel, String?> {
  final BaseMedicalCentersRepository repository;

  GetMedicalCenterSpecialtiesUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, MedicalCenterSpecialtiesResponseModel>> call(
    String? params,
  ) async {
    try {
      return Right(await repository.getSpecialtiesApi(params));
    } catch (e) {
      return Left(
        e is ErrorApiModel ? e : ErrorApiModel.identifyError(error: e),
      );
    }
  }
}
