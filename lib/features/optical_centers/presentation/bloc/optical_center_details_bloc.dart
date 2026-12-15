import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_center_profile_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/toggle_optical_center_favorite_use_case.dart';

part 'optical_center_details_event.dart';
part 'optical_center_details_state.dart';

class OpticalCenterDetailsBloc
    extends Bloc<OpticalCenterDetailsEvent, OpticalCenterDetailsState> {
  final GetOpticalCenterProfileUseCase getProfileUseCase;
  final ToggleOpticalCenterFavoriteUseCase toggleFavoriteUseCase;

  OpticalCenterDetailsBloc({
    required this.getProfileUseCase,
    required this.toggleFavoriteUseCase,
  }) : super(OpticalCenterDetailsLoadingState()) {
    on<FetchOpticalCenterDetailsEvent>(_onFetch);
    on<ChangeOpticalCenterTabEvent>(_onChangeTab);
    on<ToggleOpticalCenterDetailsFavoriteEvent>(_onToggleFavorite);
  }

  Future<void> _onFetch(
    FetchOpticalCenterDetailsEvent event,
    Emitter<OpticalCenterDetailsState> emit,
  ) async {
    emit(OpticalCenterDetailsLoadingState());
    final result = await getProfileUseCase(event.id);
    emit(
      result.fold(
        (failure) => OpticalCenterDetailsErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
        (profile) => OpticalCenterDetailsLoadedState(
          profile: profile,
          isFavorite: profile.header.isFavorite,
        ),
      ),
    );
  }

  void _onChangeTab(
    ChangeOpticalCenterTabEvent event,
    Emitter<OpticalCenterDetailsState> emit,
  ) {
    final current = state;
    if (current is OpticalCenterDetailsLoadedState) {
      emit(current.copyWith(activeTab: event.tabIndex));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleOpticalCenterDetailsFavoriteEvent event,
    Emitter<OpticalCenterDetailsState> emit,
  ) async {
    final current = state;
    if (current is! OpticalCenterDetailsLoadedState || current.isToggling) {
      return;
    }
    emit(current.copyWith(isToggling: true));
    final result = await toggleFavoriteUseCase(current.profile.header.id);
    result.fold(
      (failure) => emit(
        current.copyWith(
          isToggling: false,
          favoriteError: failure.message,
          favoriteErrorIsKey: failure.isMessageLocalizationKey,
        ),
      ),
      (response) => emit(
        current.copyWith(isToggling: false, isFavorite: response.isFavorite),
      ),
    );
  }
}
