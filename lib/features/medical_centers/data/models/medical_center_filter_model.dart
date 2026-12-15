import 'package:equatable/equatable.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';

/// `sortBy` query value (MedicalCenterSortBy) of the shared sort option.
extension MedicalCenterSortOptionApi on HospitalSortOption {
  String get medicalCenterApiValue =>
      this == HospitalSortOption.nearest ? 'Nearest' : 'HighestRating';
}

class MedicalCenterFilterModel extends Equatable {
  final String? governorate;
  final String? governorateId;
  final String? area;
  final String? areaId;
  final String locationMode; // 'area' or 'saved'
  final String? specialty;
  final String? specialtyId;
  final String? insuranceCompany;
  final String? insuranceCompanyId;

  const MedicalCenterFilterModel({
    this.governorate,
    this.governorateId,
    this.area,
    this.areaId,
    this.locationMode = 'area',
    this.specialty,
    this.specialtyId,
    this.insuranceCompany,
    this.insuranceCompanyId,
  });

  static const initial = MedicalCenterFilterModel();

  MedicalCenterFilterModel copyWith({
    String? governorate,
    String? governorateId,
    String? area,
    String? areaId,
    String? locationMode,
    String? specialty,
    String? specialtyId,
    String? insuranceCompany,
    String? insuranceCompanyId,
    bool clearGovernorate = false,
    bool clearArea = false,
    bool clearSpecialty = false,
    bool clearInsurance = false,
  }) {
    return MedicalCenterFilterModel(
      governorate: clearGovernorate ? null : (governorate ?? this.governorate),
      governorateId: clearGovernorate
          ? null
          : (governorateId ?? this.governorateId),
      area: clearArea ? null : (area ?? this.area),
      areaId: clearArea ? null : (areaId ?? this.areaId),
      locationMode: locationMode ?? this.locationMode,
      specialty: clearSpecialty ? null : (specialty ?? this.specialty),
      specialtyId: clearSpecialty ? null : (specialtyId ?? this.specialtyId),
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
      (_has(specialtyId) ? 1 : 0) +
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
    specialty,
    specialtyId,
    insuranceCompany,
    insuranceCompanyId,
  ];
}
