import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';

abstract class BaseMedicalCentersRepository {
  Future<MedicalCenterSpecialtiesResponseModel> getSpecialtiesApi(
    String? search,
  );
  Future<MedicalCentersResponseModel> getMedicalCentersApi(
    MedicalCenterListSendModel sendModel,
  );
  Future<MedicalCenterProfileModel> getProfileApi(String id);
  Future<MedicalCenterFavoriteResponseModel> toggleFavoriteApi(String id);
  Future<InsuranceCompaniesResponseModel> getInsuranceCompaniesApi();
  Future<GovernoratesResponseModel> getGovernoratesApi();
}
