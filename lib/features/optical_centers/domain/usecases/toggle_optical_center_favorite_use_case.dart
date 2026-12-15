import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';

class ToggleOpticalCenterFavoriteUseCase
    extends BaseUseCase<OpticalCenterFavoriteResponseModel, String> {
  final BaseOpticalCentersRepository repository;

  ToggleOpticalCenterFavoriteUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, OpticalCenterFavoriteResponseModel>> call(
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
