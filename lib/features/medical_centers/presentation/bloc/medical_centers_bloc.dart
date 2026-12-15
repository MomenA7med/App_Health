import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/domain/entities/medical_centers_ui_response.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_centers_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/toggle_medical_center_favorite_use_case.dart';

part 'medical_centers_event.dart';
part 'medical_centers_state.dart';

class MedicalCentersBloc
    extends Bloc<MedicalCentersEvent, MedicalCentersState> {
  final GetMedicalCentersUseCase getMedicalCentersUseCase;
  final ToggleMedicalCenterFavoriteUseCase toggleFavoriteUseCase;

  /// Favorite flags confirmed by the backend, overriding the list items.
  final Map<String, bool> _favorites = {};
  final Set<String> _togglingIds = {};

  /// Only the response of the latest request is applied.
  int _latestRequestId = 0;

  MedicalCentersBloc({
    required this.getMedicalCentersUseCase,
    required this.toggleFavoriteUseCase,
  }) : super(MedicalCentersInitialState()) {
    on<GetMedicalCentersEvent>(_onGet);
    on<NoMoreMedicalCentersEvent>(
      (_, emit) => emit(NoMoreMedicalCentersState()),
    );
    on<ToggleMedicalCenterFavoriteEvent>(_onToggleFavorite);
  }

  bool isFavorite(String id, bool fallback) => _favorites[id] ?? fallback;

  Future<void> _onGet(
    GetMedicalCentersEvent event,
    Emitter<MedicalCentersState> emit,
  ) async {
    final requestId = ++_latestRequestId;
    emit(
      event.isFirstLoad()
          ? MedicalCentersLoadingState()
          : MedicalCentersPagingLoadingState(),
    );

    final result = await getMedicalCentersUseCase(event.sendModel);
    if (requestId != _latestRequestId) return;

    emit(
      result.fold(
        (failure) => MedicalCentersErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
        (response) => MedicalCentersLoadedState(response),
      ),
    );
  }

  Future<void> _onToggleFavorite(
    ToggleMedicalCenterFavoriteEvent event,
    Emitter<MedicalCentersState> emit,
  ) async {
    if (!_togglingIds.add(event.id)) return;
    final result = await toggleFavoriteUseCase(event.id);
    _togglingIds.remove(event.id);
    result.fold(
      (failure) => emit(
        MedicalCenterFavoriteErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
      ),
      (response) {
        _favorites[event.id] = response.isFavorite;
        emit(MedicalCenterFavoriteChangedState(event.id, response.isFavorite));
      },
    );
  }
}
