import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_details_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'request_details_event.dart';
part 'request_details_state.dart';

class RequestDetailsBloc
    extends Bloc<RequestDetailsEvent, RequestDetailsState> {
  final GetRequestDetailsUseCase getRequestDetailsUseCase;
  final CancelRequestUseCase cancelRequestUseCase;

  RequestDetailsBloc({
    required this.getRequestDetailsUseCase,
    required this.cancelRequestUseCase,
  }) : super(RequestDetailsLoadingState()) {
    on<GetRequestDetailsEvent>(_onGetDetails);
    on<CancelRequestEvent>(_onCancel);
  }

  Future<void> _onGetDetails(
    GetRequestDetailsEvent event,
    Emitter<RequestDetailsState> emit,
  ) async {
    emit(RequestDetailsLoadingState());
    final result = await getRequestDetailsUseCase(event.requestId);
    emit(
      result.fold(
        (error) => RequestDetailsErrorState(
          error.message,
          error.isMessageLocalizationKey,
        ),
        (response) => RequestDetailsLoadedState(response.data),
      ),
    );
  }

  Future<void> _onCancel(
    CancelRequestEvent event,
    Emitter<RequestDetailsState> emit,
  ) async {
    emit(RequestCancellingState());
    final result = await cancelRequestUseCase(event.requestId);
    emit(
      result.fold(
        (error) => RequestCancelErrorState(
          error.message,
          error.isMessageLocalizationKey,
        ),
        RequestCancelledState.new,
      ),
    );
  }
}
