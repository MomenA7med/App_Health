import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:dartz/dartz.dart';

class GetMyRequestsUseCase
    extends BaseUseCase<MyRequestsResponseModel, MyRequestsSendModel> {
  final BaseMyRequestsRepository repository;

  GetMyRequestsUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, MyRequestsResponseModel>> call(
    MyRequestsSendModel params,
  ) async {
    try {
      return Right(await repository.getMyRequests(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
