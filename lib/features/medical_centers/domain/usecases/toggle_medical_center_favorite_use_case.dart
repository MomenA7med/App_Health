import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';

class ToggleMedicalCenterFavoriteUseCase
    extends BaseUseCase<MedicalCenterFavoriteResponseModel, String> {
  final BaseMedicalCentersRepository repository;

  ToggleMedicalCenterFavoriteUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, MedicalCenterFavoriteResponseModel>> call(
    String params,
  ) async {
    try {
      return Right(await repository.toggleFavoriteApi(params));
    } catch (e) {
      return Left(
        e is ErrorApiModel ? e : ErrorApiModel.identifyError(error: e),
      );
    }
  }
}
