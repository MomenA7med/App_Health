part of 'optical_center_details_bloc.dart';

abstract class OpticalCenterDetailsState extends Equatable {
  const OpticalCenterDetailsState();

  @override
  List<Object?> get props => [];
}

class OpticalCenterDetailsLoadingState extends OpticalCenterDetailsState {}

class OpticalCenterDetailsLoadedState extends OpticalCenterDetailsState {
  final OpticalCenterProfileModel profile;

  /// 0: services, 1: insurance, 2: about.
  final int activeTab;
  final bool isFavorite;
  final bool isToggling;
  final String? favoriteError;
  final bool favoriteErrorIsKey;

  const OpticalCenterDetailsLoadedState({
    required this.profile,
    this.activeTab = 0,
    required this.isFavorite,
    this.isToggling = false,
    this.favoriteError,
    this.favoriteErrorIsKey = false,
  });

  /// [favoriteError] is intentionally reset on every copy so that an error is
  /// only reported once.
  OpticalCenterDetailsLoadedState copyWith({
    int? activeTab,
    bool? isFavorite,
    bool? isToggling,
    String? favoriteError,
    bool favoriteErrorIsKey = false,
  }) {
    return OpticalCenterDetailsLoadedState(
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

class OpticalCenterDetailsErrorState extends OpticalCenterDetailsState {
  final String message;
  final bool isLocalizationKey;

  const OpticalCenterDetailsErrorState(this.message, this.isLocalizationKey);

  @override
  List<Object?> get props => [message, isLocalizationKey];
}
