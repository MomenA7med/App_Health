import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/domain/entities/optical_centers_ui_response.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_centers_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/toggle_optical_center_favorite_use_case.dart';

part 'optical_centers_event.dart';
part 'optical_centers_state.dart';

class OpticalCentersBloc
    extends Bloc<OpticalCentersEvent, OpticalCentersState> {
  final GetOpticalCentersUseCase getOpticalCentersUseCase;
  final ToggleOpticalCenterFavoriteUseCase toggleFavoriteUseCase;

  /// Favorite flags confirmed by the backend, overriding the list items.
  final Map<String, bool> _favorites = {};
  final Set<String> _togglingIds = {};

  /// Only the response of the latest request is applied.
  int _latestRequestId = 0;

  OpticalCentersBloc({
    required this.getOpticalCentersUseCase,
    required this.toggleFavoriteUseCase,
  }) : super(OpticalCentersInitialState()) {
    on<GetOpticalCentersEvent>(_onGet);
    on<NoMoreOpticalCentersEvent>(
      (_, emit) => emit(NoMoreOpticalCentersState()),
    );
    on<ToggleOpticalCenterFavoriteEvent>(_onToggleFavorite);
  }

  bool isFavorite(String id, bool fallback) => _favorites[id] ?? fallback;

  Future<void> _onGet(
    GetOpticalCentersEvent event,
    Emitter<OpticalCentersState> emit,
  ) async {
    final requestId = ++_latestRequestId;
    emit(
      event.isFirstLoad()
          ? OpticalCentersLoadingState()
          : OpticalCentersPagingLoadingState(),
    );

    final result = await getOpticalCentersUseCase(event.sendModel);
    if (requestId != _latestRequestId) return;

    emit(
      result.fold(
        (failure) => OpticalCentersErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
        (response) => OpticalCentersLoadedState(response),
      ),
    );
  }

  Future<void> _onToggleFavorite(
    ToggleOpticalCenterFavoriteEvent event,
    Emitter<OpticalCentersState> emit,
  ) async {
    if (!_togglingIds.add(event.id)) return;
    final result = await toggleFavoriteUseCase(event.id);
    _togglingIds.remove(event.id);
    result.fold(
      (failure) => emit(
        OpticalCenterFavoriteErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
      ),
      (response) {
        _favorites[event.id] = response.isFavorite;
        emit(OpticalCenterFavoriteChangedState(event.id, response.isFavorite));
      },
    );
  }
}
