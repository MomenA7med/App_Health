part of 'optical_center_details_bloc.dart';

abstract class OpticalCenterDetailsEvent extends Equatable {
  const OpticalCenterDetailsEvent();

  @override
  List<Object?> get props => [];
}

class FetchOpticalCenterDetailsEvent extends OpticalCenterDetailsEvent {
  final String id;

  const FetchOpticalCenterDetailsEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class ChangeOpticalCenterTabEvent extends OpticalCenterDetailsEvent {
  final int tabIndex;

  const ChangeOpticalCenterTabEvent(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class ToggleOpticalCenterDetailsFavoriteEvent
    extends OpticalCenterDetailsEvent {
  const ToggleOpticalCenterDetailsFavoriteEvent();
}
