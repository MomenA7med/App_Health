part of 'medical_center_specialties_bloc.dart';

abstract class MedicalCenterSpecialtiesEvent extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetMedicalCenterSpecialtiesEvent extends MedicalCenterSpecialtiesEvent {
  final String? search;

  GetMedicalCenterSpecialtiesEvent({this.search});
}
