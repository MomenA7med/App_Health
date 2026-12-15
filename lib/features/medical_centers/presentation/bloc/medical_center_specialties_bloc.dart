import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_specialties_use_case.dart';

part 'medical_center_specialties_event.dart';
part 'medical_center_specialties_state.dart';

class MedicalCenterSpecialtiesBloc
    extends Bloc<MedicalCenterSpecialtiesEvent, MedicalCenterSpecialtiesState> {
  final GetMedicalCenterSpecialtiesUseCase getSpecialtiesUseCase;

  MedicalCenterSpecialtiesBloc({required this.getSpecialtiesUseCase})
    : super(MedicalCenterSpecialtiesLoadingState()) {
    on<GetMedicalCenterSpecialtiesEvent>(_onGet);
  }

  Future<void> _onGet(
    GetMedicalCenterSpecialtiesEvent event,
    Emitter<MedicalCenterSpecialtiesState> emit,
  ) async {
    emit(MedicalCenterSpecialtiesLoadingState());
    final result = await getSpecialtiesUseCase(event.search);
    emit(
      result.fold(
        (failure) => MedicalCenterSpecialtiesErrorState(
          failure.message,
          failure.isMessageLocalizationKey,
        ),
        (response) => MedicalCenterSpecialtiesLoadedState(response.data),
      ),
    );
  }
}
