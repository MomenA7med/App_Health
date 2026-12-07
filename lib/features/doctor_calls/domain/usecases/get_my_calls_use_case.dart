import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_doctor_call_repository.dart';
import 'package:dartz/dartz.dart';

class GetMyCallsUseCase extends BaseUseCase<List<CallDetailModel>, CallStatus> {
  final BaseDoctorCallRepository repository;

  GetMyCallsUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, List<CallDetailModel>>> call(
    CallStatus params,
  ) async {
    try {
      return Right(await repository.getMyCalls(params));
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
