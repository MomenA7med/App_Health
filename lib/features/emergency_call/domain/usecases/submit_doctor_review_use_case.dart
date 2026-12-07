import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';
import 'package:dartz/dartz.dart';

class SubmitDoctorReviewUseCase
    extends BaseUseCase<Unit, SubmitReviewSendModel> {
  final BaseEmergencyCallRepository repository;

  SubmitDoctorReviewUseCase(this.repository);

  @override
  Future<Either<ErrorApiModel, Unit>> call(SubmitReviewSendModel params) async {
    try {
      await repository.submitDoctorReview(params);
      return const Right(unit);
    } catch (error) {
      return Left(
        error is ErrorApiModel
            ? error
            : ErrorApiModel.identifyError(error: error),
      );
    }
  }
}
