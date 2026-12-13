import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/usecases/confirm_request_target_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_reply_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'request_reply_event.dart';
part 'request_reply_state.dart';

class RequestReplyBloc extends Bloc<RequestReplyEvent, RequestReplyState> {
  final GetRequestReplyUseCase getRequestReplyUseCase;
  final ConfirmRequestTargetUseCase confirmRequestTargetUseCase;

  RequestReplyBloc({
    required this.getRequestReplyUseCase,
    required this.confirmRequestTargetUseCase,
  }) : super(RequestReplyLoadingState()) {
    on<GetRequestReplyEvent>(_onGetReply);
    on<ConfirmRequestReplyEvent>(_onConfirm);
  }

  Future<void> _onGetReply(
    GetRequestReplyEvent event,
    Emitter<RequestReplyState> emit,
  ) async {
    emit(RequestReplyLoadingState());
    final result = await getRequestReplyUseCase(event.params);
    emit(
      result.fold(
        (error) => RequestReplyErrorState(
          error.message,
          error.isMessageLocalizationKey,
        ),
        (response) => RequestReplyLoadedState(response.data),
      ),
    );
  }

  Future<void> _onConfirm(
    ConfirmRequestReplyEvent event,
    Emitter<RequestReplyState> emit,
  ) async {
    emit(RequestConfirmingState());
    final result = await confirmRequestTargetUseCase(event.params);
    emit(
      result.fold(
        (error) => RequestConfirmErrorState(
          error.message,
          error.isMessageLocalizationKey,
        ),
        (response) => RequestConfirmedState(response.data),
      ),
    );
  }
}
