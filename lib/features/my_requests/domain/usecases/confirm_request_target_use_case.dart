import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_reply_use_case.dart';
import 'package:dartz/dartz.dart';

class ConfirmRequestTargetUseCase
    extends BaseUseCase<RequestConfirmationResponseModel, RequestTargetParams> {
  final BaseMyRequestsRepository repository;

  ConfirmRequestTargetUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, RequestConfirmationResponseModel>> call(
    RequestTargetParams params,
  ) async {
    try {
      return Right(
        await repository.confirmRequestTarget(
          params.requestId,
          params.targetId,
        ),
      );
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
