import 'package:app_health/features/core/data/models/meta/paging_send_model.dart';
import 'package:app_health/utils/extensions/extension_string.dart';

/// Query of `GET /api/v1/medical-centers/filter`.
class MedicalCenterListSendModel {
  PagingListSendModel pagination;

  /// `HighestRating` or `Nearest` (MedicalCenterSortBy).
  String? sortBy;
  String? specialtyId;
  String? governorateId;
  String? areaId;
  String? insuranceCompanyId;
  int? locationStrategy;

  MedicalCenterListSendModel({
    required this.pagination,
    this.sortBy,
    this.specialtyId,
    this.governorateId,
    this.areaId,
    this.insuranceCompanyId,
    this.locationStrategy,
  });

  static bool _has(String? v) => v != null && v.isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'page': pagination.pageNumber,
      'pageSize': pagination.pageSize,
      if (pagination.searchText.isNotNullOrNotEmpty)
        'search': pagination.searchText,
      if (_has(sortBy)) 'sortBy': sortBy,
      if (_has(specialtyId)) 'specialtyId': specialtyId,
      if (_has(governorateId)) 'governorateId': governorateId,
      if (_has(areaId)) 'areaId': areaId,
      if (_has(insuranceCompanyId)) 'insuranceCompanyId': insuranceCompanyId,
      if (locationStrategy != null) 'locationStrategy': locationStrategy,
    };
  }
}
