import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';

class GetOpticalCenterProfileUseCase
    extends BaseUseCase<OpticalCenterProfileModel, String> {
  final BaseOpticalCentersRepository repository;

  GetOpticalCenterProfileUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, OpticalCenterProfileModel>> call(
    String params,
  ) async {
    try {
      return Right(await repository.getProfileApi(params));
    } catch (e) {
      return Left(
        e is ErrorApiModel ? e : ErrorApiModel.identifyError(error: e),
      );
    }
  }
}
