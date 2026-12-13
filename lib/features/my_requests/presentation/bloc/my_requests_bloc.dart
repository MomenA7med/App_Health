import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_my_requests_use_case.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'my_requests_event.dart';
part 'my_requests_state.dart';

class MyRequestsBloc extends Bloc<MyRequestsEvent, MyRequestsState> {
  final GetMyRequestsUseCase getMyRequestsUseCase;
  int _latestRequestId = 0;

  MyRequestsBloc({required this.getMyRequestsUseCase})
    : super(MyRequestsInitialState()) {
    on<GetMyRequestsEvent>(_onGetMyRequests);
  }

  Future<void> _onGetMyRequests(
    GetMyRequestsEvent event,
    Emitter<MyRequestsState> emit,
  ) async {
    final int requestId = ++_latestRequestId;
    emit(
      event.sendModel.page == 1
          ? MyRequestsLoadingState()
          : MyRequestsPagingLoadingState(),
    );

    final result = await getMyRequestsUseCase(event.sendModel);

    // A newer search or refresh replaced this request.
    if (requestId != _latestRequestId) return;

    emit(
      result.fold(
        (error) =>
            MyRequestsErrorState(error.message, error.isMessageLocalizationKey),
        MyRequestsLoadedState.new,
      ),
    );
  }
}
