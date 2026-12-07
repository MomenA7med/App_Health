part of 'emergency_doctors_bloc.dart';

abstract class EmergencyDoctorsEvent extends Equatable {
  const EmergencyDoctorsEvent();

  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetEmergencyDoctorsEvent extends EmergencyDoctorsEvent {
  final EmergencyDoctorsSendModel sendModel;

  const GetEmergencyDoctorsEvent(this.sendModel);
}

class ToggleEmergencyDoctorFavoriteEvent extends EmergencyDoctorsEvent {
  final EmergencyDoctorModel doctor;

  const ToggleEmergencyDoctorFavoriteEvent(this.doctor);
}
