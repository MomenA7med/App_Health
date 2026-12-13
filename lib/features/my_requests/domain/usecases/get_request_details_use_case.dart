import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:dartz/dartz.dart';

class GetRequestDetailsUseCase
    extends BaseUseCase<RequestDetailsResponseModel, String> {
  final BaseMyRequestsRepository repository;

  GetRequestDetailsUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, RequestDetailsResponseModel>> call(
    String params,
  ) async {
    try {
      return Right(await repository.getRequestDetails(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
