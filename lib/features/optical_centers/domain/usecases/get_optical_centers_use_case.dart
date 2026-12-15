import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/domain/entities/optical_centers_ui_response.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';

class GetOpticalCentersUseCase
    extends BaseUseCase<OpticalCentersUiResponse, OpticalCenterListSendModel> {
  final BaseOpticalCentersRepository repository;

  GetOpticalCentersUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, OpticalCentersUiResponse>> call(
    OpticalCenterListSendModel params,
  ) async {
    try {
      return Right(
        OpticalCentersUiResponse.fromApiModel(
          await repository.getOpticalCentersApi(params),
        ),
      );
    } catch (e) {
      return Left(
        e is ErrorApiModel ? e : ErrorApiModel.identifyError(error: e),
      );
    }
  }
}
