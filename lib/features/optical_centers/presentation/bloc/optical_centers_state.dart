part of 'optical_centers_bloc.dart';

abstract class OpticalCentersState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class OpticalCentersInitialState extends OpticalCentersState {}

class OpticalCentersLoadingState extends OpticalCentersState {}

class OpticalCentersPagingLoadingState extends OpticalCentersState {}

class OpticalCentersLoadedState extends OpticalCentersState {
  final OpticalCentersUiResponse response;

  OpticalCentersLoadedState(this.response);
}

class OpticalCentersErrorState extends OpticalCentersState {
  final String message;
  final bool isLocalizationKey;

  OpticalCentersErrorState(this.message, this.isLocalizationKey);
}

class NoMoreOpticalCentersState extends OpticalCentersState {
  @override
  List<Object?> get props => [];
}

class OpticalCenterFavoriteChangedState extends OpticalCentersState {
  final String id;
  final bool isFavorite;

  OpticalCenterFavoriteChangedState(this.id, this.isFavorite);
}

class OpticalCenterFavoriteErrorState extends OpticalCentersState {
  final String message;
  final bool isLocalizationKey;

  OpticalCenterFavoriteErrorState(this.message, this.isLocalizationKey);
}
