import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:dartz/dartz.dart';

class CancelRequestUseCase
    extends BaseUseCase<RequestCancellationResponseModel, String> {
  final BaseMyRequestsRepository repository;

  CancelRequestUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, RequestCancellationResponseModel>> call(
    String params,
  ) async {
    try {
      return Right(await repository.cancelRequest(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
