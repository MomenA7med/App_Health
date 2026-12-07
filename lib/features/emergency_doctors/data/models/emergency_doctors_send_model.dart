import 'package:app_health/features/emergency_doctors/data/models/emergency_doctor_filter_model.dart';
import 'package:equatable/equatable.dart';

class EmergencyDoctorsSendModel extends Equatable {
  final String specialtyId;
  final String? search;
  final EmergencyDoctorGender gender;
  final EmergencyDoctorMinimumRating minimumRating;
  final EmergencyDoctorSort sortBy;
  final int page;
  final int pageSize;

  const EmergencyDoctorsSendModel({
    required this.specialtyId,
    this.search,
    this.gender = EmergencyDoctorGender.all,
    this.minimumRating = EmergencyDoctorMinimumRating.all,
    this.sortBy = EmergencyDoctorSort.suggested,
    this.page = 1,
    this.pageSize = 10,
  });

  Map<String, dynamic> toMap() {
    final String trimmedSearch = search?.trim() ?? '';
    return {
      'specialtyId': specialtyId,
      if (trimmedSearch.isNotEmpty) 'search': trimmedSearch,
      if (gender.apiValue != null) 'genderFilter': gender.apiValue,
      if (minimumRating.apiValue != null)
        'minimumRatingFilter': minimumRating.apiValue,
      if (sortBy.apiValue != null) 'sortBy': sortBy.apiValue,
      'page': page,
      'pageSize': pageSize,
    };
  }

  @override
  List<Object?> get props => [
    specialtyId,
    search,
    gender,
    minimumRating,
    sortBy,
    page,
    pageSize,
  ];
}
