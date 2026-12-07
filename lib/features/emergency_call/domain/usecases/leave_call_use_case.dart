import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';
import 'package:dartz/dartz.dart';

class LeaveCallUseCase extends BaseUseCase<CallDetailModel, String> {
  final BaseEmergencyCallRepository repository;

  LeaveCallUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, CallDetailModel>> call(String params) async {
    try {
      return Right(await repository.leaveCall(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
