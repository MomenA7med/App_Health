import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_service_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';

abstract class BaseOpticalCentersRepository {
  Future<OpticalCenterServicesResponseModel> getServicesApi(String? search);
  Future<OpticalCentersResponseModel> getOpticalCentersApi(
    OpticalCenterListSendModel sendModel,
  );
  Future<OpticalCenterProfileModel> getProfileApi(String id);
  Future<OpticalCenterFavoriteResponseModel> toggleFavoriteApi(String id);
  Future<InsuranceCompaniesResponseModel> getInsuranceCompaniesApi();
  Future<GovernoratesResponseModel> getGovernoratesApi();
}
