part of 'medical_centers_bloc.dart';

abstract class MedicalCentersState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class MedicalCentersInitialState extends MedicalCentersState {}

class MedicalCentersLoadingState extends MedicalCentersState {}

class MedicalCentersPagingLoadingState extends MedicalCentersState {}

class MedicalCentersLoadedState extends MedicalCentersState {
  final MedicalCentersUiResponse response;

  MedicalCentersLoadedState(this.response);
}

class MedicalCentersErrorState extends MedicalCentersState {
  final String message;
  final bool isLocalizationKey;

  MedicalCentersErrorState(this.message, this.isLocalizationKey);
}

class NoMoreMedicalCentersState extends MedicalCentersState {
  @override
  List<Object?> get props => [];
}

class MedicalCenterFavoriteChangedState extends MedicalCentersState {
  final String id;
  final bool isFavorite;

  MedicalCenterFavoriteChangedState(this.id, this.isFavorite);
}

class MedicalCenterFavoriteErrorState extends MedicalCentersState {
  final String message;
  final bool isLocalizationKey;

  MedicalCenterFavoriteErrorState(this.message, this.isLocalizationKey);
}
