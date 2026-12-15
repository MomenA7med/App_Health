import 'package:equatable/equatable.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';

/// `sortBy` query value (OpticalCenterSortBy) of the shared sort option.
extension OpticalCenterSortOptionApi on HospitalSortOption {
  String get opticalCenterApiValue =>
      this == HospitalSortOption.nearest ? 'Nearest' : 'HighestRating';
}

class OpticalCenterFilterModel extends Equatable {
  final String? governorate;
  final String? governorateId;
  final String? area;
  final String? areaId;
  final String locationMode; // 'area' or 'saved'
  final String? service;
  final String? serviceId;
  final String? insuranceCompany;
  final String? insuranceCompanyId;

  const OpticalCenterFilterModel({
    this.governorate,
    this.governorateId,
    this.area,
    this.areaId,
    this.locationMode = 'area',
    this.service,
    this.serviceId,
    this.insuranceCompany,
    this.insuranceCompanyId,
  });

  static const initial = OpticalCenterFilterModel();

  OpticalCenterFilterModel copyWith({
    String? governorate,
    String? governorateId,
    String? area,
    String? areaId,
    String? locationMode,
    String? service,
    String? serviceId,
    String? insuranceCompany,
    String? insuranceCompanyId,
    bool clearGovernorate = false,
    bool clearArea = false,
    bool clearService = false,
    bool clearInsurance = false,
  }) {
    return OpticalCenterFilterModel(
      governorate: clearGovernorate ? null : (governorate ?? this.governorate),
      governorateId: clearGovernorate
          ? null
          : (governorateId ?? this.governorateId),
      area: clearArea ? null : (area ?? this.area),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      locationMode: locationMode ?? this.locationMode,
      service: clearService ? null : (service ?? this.service),
      serviceId: clearService ? null : (serviceId ?? this.serviceId),
      insuranceCompany: clearInsurance
          ? null
          : (insuranceCompany ?? this.insuranceCompany),
      insuranceCompanyId: clearInsurance
          ? null
          : (insuranceCompanyId ?? this.insuranceCompanyId),
    );
  }

  static bool _has(String? v) => v != null && v.isNotEmpty;

  int get activeFiltersCount =>
      (_has(governorateId) || _has(governorate) ? 1 : 0) +
      (_has(areaId) || _has(area) ? 1 : 0) +
      (_has(serviceId) ? 1 : 0) +
      (_has(insuranceCompanyId) ? 1 : 0) +
      (locationMode == 'saved' ? 1 : 0);

  bool get hasActiveFilters => activeFiltersCount > 0;

  @override
  List<Object?> get props => [
    governorate,
    governorateId,
    area,
    areaId,
    locationMode,
    service,
    serviceId,
    insuranceCompany,
    insuranceCompanyId,
  ];
}
