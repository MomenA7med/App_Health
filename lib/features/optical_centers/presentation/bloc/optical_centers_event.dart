part of 'optical_centers_bloc.dart';

abstract class OpticalCentersEvent extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetOpticalCentersEvent extends OpticalCentersEvent {
  final OpticalCenterListSendModel sendModel;

  GetOpticalCentersEvent({required this.sendModel});

  bool isFirstLoad() => sendModel.pagination.pageNumber == 1;
}

class NoMoreOpticalCentersEvent extends OpticalCentersEvent {
  @override
  List<Object?> get props => [];
}

class ToggleOpticalCenterFavoriteEvent extends OpticalCentersEvent {
  final String id;

  ToggleOpticalCenterFavoriteEvent(this.id);
}
