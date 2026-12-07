import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';
import 'package:app_health/features/emergency_doctors/domain/usecases/get_emergency_doctors_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'emergency_doctors_event.dart';
part 'emergency_doctors_state.dart';

class EmergencyDoctorsBloc
    extends Bloc<EmergencyDoctorsEvent, EmergencyDoctorsState> {
  final GetEmergencyDoctorsUseCase getEmergencyDoctorsUseCase;
  final Map<String, bool> _favoriteOverrides = {};
  int _latestRequestId = 0;

  EmergencyDoctorsBloc({required this.getEmergencyDoctorsUseCase})
    : super(EmergencyDoctorsInitialState()) {
    on<GetEmergencyDoctorsEvent>(_onGetEmergencyDoctors);
    on<ToggleEmergencyDoctorFavoriteEvent>(_onToggleFavorite);
  }

  bool isFavorite(EmergencyDoctorModel doctor) =>
      _favoriteOverrides[doctor.id] ?? doctor.isFavorite;

  Future<void> _onGetEmergencyDoctors(
    GetEmergencyDoctorsEvent event,
    Emitter<EmergencyDoctorsState> emit,
  ) async {
    final int requestId = ++_latestRequestId;
    emit(
      event.sendModel.page == 1
          ? EmergencyDoctorsLoadingState()
          : EmergencyDoctorsPagingLoadingState(),
    );

    final result = await getEmergencyDoctorsUseCase(event.sendModel);

    // A newer search, filter or sort replaced this request.
    if (requestId != _latestRequestId) return;

    emit(
      result.fold(
        (error) => EmergencyDoctorsErrorState(
          error.message,
          error.isMessageLocalizationKey,
        ),
        EmergencyDoctorsLoadedState.new,
      ),
    );
  }

  /// Local only, matching the doctor list screen.
  void _onToggleFavorite(
    ToggleEmergencyDoctorFavoriteEvent event,
    Emitter<EmergencyDoctorsState> emit,
  ) {
    _favoriteOverrides[event.doctor.id] = !isFavorite(event.doctor);
    emit(EmergencyDoctorsFavoriteChangedState());
  }
}
