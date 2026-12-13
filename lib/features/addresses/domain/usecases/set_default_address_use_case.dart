import 'package:dartz/dartz.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/core/failures.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/features/addresses/data/models/user_address_model.dart';
import 'package:app_health/features/addresses/domain/repositories/base_addresses_repository.dart';

/// Marks a saved address as the patient's default
/// (`PUT /api/patients/me/addresses/{addressId}/default`).
class SetDefaultAddressUseCase
    extends BaseUseCase<CreateAddressResponseModel, String> {
  final BaseAddressesRepository repository;

  SetDefaultAddressUseCase(this.repository);

  @override
  Future<Either<Failure, CreateAddressResponseModel>> call(
    String addressId,
  ) async {
    try {
      final response = await repository.setDefaultAddressApi(addressId);
      return Right(response);
    } catch (onError) {
      final ErrorApiModel errorApiModel = onError is ErrorApiModel
          ? onError
          : ErrorApiModel.identifyError(error: onError);
      return Left(errorApiModel);
    }
  }
}
