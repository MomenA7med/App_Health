part of 'emergency_doctors_bloc.dart';

abstract class EmergencyDoctorsState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class EmergencyDoctorsInitialState extends EmergencyDoctorsState {}

class EmergencyDoctorsLoadingState extends EmergencyDoctorsState {}

class EmergencyDoctorsPagingLoadingState extends EmergencyDoctorsState {}

class EmergencyDoctorsLoadedState extends EmergencyDoctorsState {
  final EmergencyDoctorsResponseModel response;

  EmergencyDoctorsLoadedState(this.response);
}

class EmergencyDoctorsErrorState extends EmergencyDoctorsState {
  final String errorMessage;
  final bool isLocalizationKey;

  EmergencyDoctorsErrorState(this.errorMessage, this.isLocalizationKey);
}

class EmergencyDoctorsFavoriteChangedState extends EmergencyDoctorsState {}
