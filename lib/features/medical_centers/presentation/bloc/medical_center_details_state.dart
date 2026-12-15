part of 'medical_center_details_bloc.dart';

abstract class MedicalCenterDetailsState extends Equatable {
  const MedicalCenterDetailsState();

  @override
  List<Object?> get props => [];
}

class MedicalCenterDetailsLoadingState extends MedicalCenterDetailsState {}

class MedicalCenterDetailsLoadedState extends MedicalCenterDetailsState {
  final MedicalCenterProfileModel profile;

  /// 0: specialties, 1: insurance, 2: about.
  final int activeTab;
  final bool isFavorite;
  final bool isToggling;
  final String? favoriteError;
  final bool favoriteErrorIsKey;

  const MedicalCenterDetailsLoadedState({
    required this.profile,
    this.activeTab = 0,
    required this.isFavorite,
    this.isToggling = false,
    this.favoriteError,
    this.favoriteErrorIsKey = false,
  });

  /// [favoriteError] is intentionally reset on every copy so that an error is
  /// only reported once.
  MedicalCenterDetailsLoadedState copyWith({
    int? activeTab,
    bool? isFavorite,
    bool? isToggling,
    String? favoriteError,
    bool favoriteErrorIsKey = false,
  }) {
    return MedicalCenterDetailsLoadedState(
      profile: profile,
      activeTab: activeTab ?? this.activeTab,
      isFavorite: isFavorite ?? this.isFavorite,
      isToggling: isToggling ?? this.isToggling,
      favoriteError: favoriteError,
      favoriteErrorIsKey: favoriteErrorIsKey,
    );
  }

  @override
  List<Object?> get props => [
    profile,
    activeTab,
    isFavorite,
    isToggling,
    favoriteError,
    favoriteErrorIsKey,
  ];
}

class MedicalCenterDetailsErrorState extends MedicalCenterDetailsState {
  final String message;
  final bool isLocalizationKey;

  const MedicalCenterDetailsErrorState(this.message, this.isLocalizationKey);

  @override
  List<Object?> get props => [message, isLocalizationKey];
}
