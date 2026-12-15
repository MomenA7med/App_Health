import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';

class MedicalCentersApiManager {
  final DioApiManager dioApiManager;

  MedicalCentersApiManager(this.dioApiManager);

  Future<void> getSpecialtiesApi(
    String? search,
    Future<void> Function(MedicalCenterSpecialtiesResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(
          ApiUrls.medicalCenterSpecialties,
          queryParameters: {
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
          },
        )
        .then((response) async {
          await success(
            MedicalCenterSpecialtiesResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getMedicalCentersApi(
    MedicalCenterListSendModel sendModel,
    Future<void> Function(MedicalCentersResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.medicalCentersFilter, queryParameters: sendModel.toMap())
        .then((response) async {
          await success(
            MedicalCentersResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getProfileApi(
    String id,
    Future<void> Function(MedicalCenterProfileModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.medicalCenterProfile(id))
        .then((response) async {
          await success(
            MedicalCenterProfileModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> toggleFavoriteApi(
    String id,
    Future<void> Function(MedicalCenterFavoriteResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(ApiUrls.medicalCenterFavorite(id))
        .then((response) async {
          await success(
            MedicalCenterFavoriteResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getInsuranceCompaniesApi(
    Future<void> Function(InsuranceCompaniesResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.insuranceCompanies)
        .then((response) async {
          await success(
            InsuranceCompaniesResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getGovernoratesApi(
    Future<void> Function(GovernoratesResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.governorates)
        .then((response) async {
          await success(
            GovernoratesResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }
}
