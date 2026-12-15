part of 'medical_centers_bloc.dart';

abstract class MedicalCentersEvent extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetMedicalCentersEvent extends MedicalCentersEvent {
  final MedicalCenterListSendModel sendModel;

  GetMedicalCentersEvent({required this.sendModel});

  bool isFirstLoad() => sendModel.pagination.pageNumber == 1;
}

class NoMoreMedicalCentersEvent extends MedicalCentersEvent {
  @override
  List<Object?> get props => [];
}

class ToggleMedicalCenterFavoriteEvent extends MedicalCentersEvent {
  final String id;

  ToggleMedicalCenterFavoriteEvent(this.id);
}
