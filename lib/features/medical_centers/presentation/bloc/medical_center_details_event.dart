part of 'medical_center_details_bloc.dart';

abstract class MedicalCenterDetailsEvent extends Equatable {
  const MedicalCenterDetailsEvent();

  @override
  List<Object?> get props => [];
}

class FetchMedicalCenterDetailsEvent extends MedicalCenterDetailsEvent {
  final String id;

  const FetchMedicalCenterDetailsEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class ChangeMedicalCenterTabEvent extends MedicalCenterDetailsEvent {
  final int tabIndex;

  const ChangeMedicalCenterTabEvent(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class ToggleMedicalCenterDetailsFavoriteEvent
    extends MedicalCenterDetailsEvent {
  const ToggleMedicalCenterDetailsFavoriteEvent();
}
