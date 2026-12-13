import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

/// Identifies one facility's reply inside a request.
class RequestTargetParams extends Equatable {
  final String requestId;
  final String targetId;

  const RequestTargetParams({required this.requestId, required this.targetId});

  @override
  List<Object?> get props => [requestId, targetId];
}

class GetRequestReplyUseCase
    extends BaseUseCase<RequestReplyResponseModel, RequestTargetParams> {
  final BaseMyRequestsRepository repository;

  GetRequestReplyUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, RequestReplyResponseModel>> call(
    RequestTargetParams params,
  ) async {
    try {
      return Right(
        await repository.getRequestReply(params.requestId, params.targetId),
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
