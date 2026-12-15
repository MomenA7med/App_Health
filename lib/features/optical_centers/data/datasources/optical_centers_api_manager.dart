import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_service_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';

class OpticalCentersApiManager {
  final DioApiManager dioApiManager;

  OpticalCentersApiManager(this.dioApiManager);

  Future<void> getServicesApi(
    String? search,
    Future<void> Function(OpticalCenterServicesResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(
          ApiUrls.opticalCenterServices,
          queryParameters: {
            if (search != null && search.trim().isNotEmpty)
              'search': search.trim(),
          },
        )
        .then((response) async {
          await success(
            OpticalCenterServicesResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getOpticalCentersApi(
    OpticalCenterListSendModel sendModel,
    Future<void> Function(OpticalCentersResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.opticalCentersFilter, queryParameters: sendModel.toMap())
        .then((response) async {
          await success(
            OpticalCentersResponseModel.fromJson(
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
    Future<void> Function(OpticalCenterProfileModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.opticalCenterProfile(id))
        .then((response) async {
          await success(
            OpticalCenterProfileModel.fromJson(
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
    Future<void> Function(OpticalCenterFavoriteResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(ApiUrls.opticalCenterFavorite(id))
        .then((response) async {
          await success(
            OpticalCenterFavoriteResponseModel.fromJson(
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
