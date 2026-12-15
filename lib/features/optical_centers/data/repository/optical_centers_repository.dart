import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/optical_centers/data/datasources/optical_centers_api_manager.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_service_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';

class OpticalCentersRepository implements BaseOpticalCentersRepository {
  final OpticalCentersApiManager apiManager;

  OpticalCentersRepository(this.apiManager);

  @override
  Future<OpticalCenterServicesResponseModel> getServicesApi(
    String? search,
  ) async {
    late OpticalCenterServicesResponseModel response;
    await apiManager.getServicesApi(search, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<OpticalCentersResponseModel> getOpticalCentersApi(
    OpticalCenterListSendModel sendModel,
  ) async {
    late OpticalCentersResponseModel response;
    await apiManager.getOpticalCentersApi(sendModel, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<OpticalCenterProfileModel> getProfileApi(String id) async {
    late OpticalCenterProfileModel response;
    await apiManager.getProfileApi(id, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<OpticalCenterFavoriteResponseModel> toggleFavoriteApi(
    String id,
  ) async {
    late OpticalCenterFavoriteResponseModel response;
    await apiManager.toggleFavoriteApi(id, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<InsuranceCompaniesResponseModel> getInsuranceCompaniesApi() async {
    late InsuranceCompaniesResponseModel response;
    await apiManager.getInsuranceCompaniesApi((data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<GovernoratesResponseModel> getGovernoratesApi() async {
    late GovernoratesResponseModel response;
    await apiManager.getGovernoratesApi((data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }
}
