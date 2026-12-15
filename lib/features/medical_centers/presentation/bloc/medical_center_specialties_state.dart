part of 'medical_center_specialties_bloc.dart';

abstract class MedicalCenterSpecialtiesState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class MedicalCenterSpecialtiesLoadingState
    extends MedicalCenterSpecialtiesState {}

class MedicalCenterSpecialtiesLoadedState
    extends MedicalCenterSpecialtiesState {
  final List<MedicalCenterSpecialtyModel> specialties;

  MedicalCenterSpecialtiesLoadedState(this.specialties);
}

class MedicalCenterSpecialtiesErrorState extends MedicalCenterSpecialtiesState {
  final String message;
  final bool isLocalizationKey;

  MedicalCenterSpecialtiesErrorState(this.message, this.isLocalizationKey);
}
