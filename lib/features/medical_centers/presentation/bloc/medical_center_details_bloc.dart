import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_profile_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/toggle_medical_center_favorite_use_case.dart';

part 'medical_center_details_event.dart';
part 'medical_center_details_state.dart';

class MedicalCenterDetailsBloc
    extends Bloc<MedicalCenterDetailsEvent, MedicalCenterDetailsState> {
  final GetMedicalCenterProfileUseCase getProfileUseCase;
  final ToggleMedicalCenterFavoriteUseCase toggleFavoriteUseCase;

  MedicalCenterDetailsBloc({
    required this.getProfileUseCase,
    required this.toggleFavoriteUseCase,
  }) : super(MedicalCenterDetailsLoadingState()) {
    on<FetchMedicalCenterDetailsEvent>(_onFetch);
    on<ChangeMedicalCenterTabEvent>(_onChangeTab);
    on<ToggleMedicalCenterDetailsFavoriteEvent>(_onToggleFavorite);
  }

  Future<void> _onFetch(
    FetchMedicalCenterDetailsEvent event,
    Emitter<MedicalCenterDetailsState> emit,
  ) async {
    emit(MedicalCenterDetailsLoadingState());
    final result = await getProfileUseCase(event.id);
    emit(
      result.fold(
        (failure) => MedicalCenterDetailsErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
        (profile) => MedicalCenterDetailsLoadedState(
          profile: profile,
          isFavorite: profile.header.isFavorite,
        ),
      ),
    );
  }

  void _onChangeTab(
    ChangeMedicalCenterTabEvent event,
    Emitter<MedicalCenterDetailsState> emit,
  ) {
    final current = state;
    if (current is MedicalCenterDetailsLoadedState) {
      emit(current.copyWith(activeTab: event.tabIndex));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleMedicalCenterDetailsFavoriteEvent event,
    Emitter<MedicalCenterDetailsState> emit,
  ) async {
    final current = state;
    if (current is! MedicalCenterDetailsLoadedState || current.isToggling) {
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
