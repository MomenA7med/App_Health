import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/medical_centers/data/datasources/medical_centers_api_manager.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';

class MedicalCentersRepository implements BaseMedicalCentersRepository {
  final MedicalCentersApiManager apiManager;

  MedicalCentersRepository(this.apiManager);

  @override
  Future<MedicalCenterSpecialtiesResponseModel> getSpecialtiesApi(
    String? search,
  ) async {
    late MedicalCenterSpecialtiesResponseModel response;
    await apiManager.getSpecialtiesApi(search, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<MedicalCentersResponseModel> getMedicalCentersApi(
    MedicalCenterListSendModel sendModel,
  ) async {
    late MedicalCentersResponseModel response;
    await apiManager.getMedicalCentersApi(sendModel, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<MedicalCenterProfileModel> getProfileApi(String id) async {
    late MedicalCenterProfileModel response;
    await apiManager.getProfileApi(id, (data) async {
      response = data;
    }, (error) => throw error);
    return response;
  }

  @override
  Future<MedicalCenterFavoriteResponseModel> toggleFavoriteApi(
    String id,
  ) async {
    late MedicalCenterFavoriteResponseModel response;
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
