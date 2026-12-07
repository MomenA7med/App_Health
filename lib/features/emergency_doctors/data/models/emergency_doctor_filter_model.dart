import 'package:app_health/features/medical_specialties/data/models/medical_specialties_response_model.dart';
import 'package:equatable/equatable.dart';

// The API types these filters as integers without naming the values.
// `apiValue: null` means the query parameter is not sent.

enum EmergencyDoctorGender {
  all(null),
  male(1),
  female(2);

  const EmergencyDoctorGender(this.apiValue);
  final int? apiValue;
}

enum EmergencyDoctorMinimumRating {
  all(null),
  fourAndAbove(1),
  fourAndHalfAndAbove(2);

  const EmergencyDoctorMinimumRating(this.apiValue);
  final int? apiValue;
}

enum EmergencyDoctorSort {
  suggested(null),
  highestRated(1),
  mostReviewed(2);

  const EmergencyDoctorSort(this.apiValue);
  final int? apiValue;
}

class EmergencyDoctorFilterModel extends Equatable {
  /// Null keeps the specialty the screen was opened with.
  final MedicalSpecialtyModel? specialty;
  final EmergencyDoctorGender gender;
  final EmergencyDoctorMinimumRating minimumRating;

  const EmergencyDoctorFilterModel({
    this.specialty,
    this.gender = EmergencyDoctorGender.all,
    this.minimumRating = EmergencyDoctorMinimumRating.all,
  });

  int get activeFiltersCount => [
    specialty != null,
    gender != EmergencyDoctorGender.all,
    minimumRating != EmergencyDoctorMinimumRating.all,
  ].where((isActive) => isActive).length;

  bool get hasActiveFilters => activeFiltersCount > 0;

  @override
  List<Object?> get props => [specialty?.id, gender, minimumRating];
}
