import 'dart:async';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';
import 'package:app_health/features/emergency_call/domain/usecases/cancel_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/create_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/end_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/get_call_token_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/get_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/join_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/leave_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/submit_doctor_review_use_case.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'emergency_call_event.dart';
part 'emergency_call_state.dart';

/// Returns true when camera and microphone are both granted.
typedef CallPermissionRequester = Future<bool> Function();

/// Backend error codes the flow reacts to.
abstract final class CallApiErrorCodes {
  static const callAlreadyActive = 'CALL_ALREADY_ACTIVE';
  static const doctorNotEligible = 'DOCTOR_NOT_ELIGIBLE_FOR_CALLS';
  static const callNotJoinable = 'CALL_NOT_JOINABLE';
  static const callNotCancellable = 'CALL_NOT_CANCELLABLE';
  static const zegoTokenUnavailable = 'ZEGO_TOKEN_UNAVAILABLE';
  static const reviewAlreadySubmitted = 'DOCTOR_REVIEW_ALREADY_SUBMITTED';
}

class EmergencyCallBloc extends Bloc<EmergencyCallEvent, EmergencyCallState> {
  final String doctorId;
  final BaseCallHubService hubService;
  final CallPermissionRequester requestPermissions;

  /// The server marks an unanswered call Missed 60–75 s after creation.
  /// If no event has arrived by then, start checking the status.
  final Duration missedCheckDelay;
  final Duration pollInterval;

  final CreateCallUseCase _createCall;
  final GetCallUseCase _getCall;
  final GetCallTokenUseCase _getCallToken;
  final JoinCallUseCase _joinCall;
  final LeaveCallUseCase _leaveCall;
  final EndCallUseCase _endCall;
  final CancelCallUseCase _cancelCall;
  final SubmitDoctorReviewUseCase _submitReview;

  EmergencyCallBloc({
    required this.doctorId,
    required BaseEmergencyCallRepository repository,
    required this.hubService,
    required this.requestPermissions,
    this.missedCheckDelay = const Duration(seconds: 80),
    this.pollInterval = const Duration(seconds: 5),
  }) : _createCall = CreateCallUseCase(repository),
       _getCall = GetCallUseCase(repository),
       _getCallToken = GetCallTokenUseCase(repository),
       _joinCall = JoinCallUseCase(repository),
       _leaveCall = LeaveCallUseCase(repository),
       _endCall = EndCallUseCase(repository),
       _cancelCall = CancelCallUseCase(repository),
       _submitReview = SubmitDoctorReviewUseCase(repository),
       super(const EmergencyCallPreparingState()) {
    on<StartEmergencyCallEvent>(_onStart);
    on<CancelEmergencyCallEvent>(_onCancel);
    on<RefreshEmergencyCallStatusEvent>(_onRefresh);
    on<_EmergencyCallHubEventReceived>(_onHubEvent);
    on<EmergencyCallRoomJoinedEvent>(_onRoomJoined);
    on<EmergencyCallRoomLoginFailedEvent>(_onRoomLoginFailed);
    on<EmergencyCallLocalHangUpEvent>(_onLocalHangUp);
    on<EmergencyCallRemoteHangUpEvent>(_onRemoteHangUp);
    on<SubmitEmergencyCallReviewEvent>(_onSubmitReview);
  }

  CallDetailModel? _call;

  /// Bumped on every start so responses from an earlier attempt are dropped.
  int _attempt = 0;
  bool _cancelRequested = false;
  bool _hubConnected = false;
  bool _joinedRoom = false;

  /// The call was cancelled or ended on the server, or that is in flight.
  bool _closedOnServer = false;

  /// Hub events that arrive before the create response.
  final List<CallHubEventModel> _earlyEvents = [];
  StreamSubscription<CallHubEventModel>? _hubSubscription;
  StreamSubscription<void>? _reconnectSubscription;
  Timer? _missedCheckTimer;
  Timer? _pollTimer;

  Future<void> _onStart(
    StartEmergencyCallEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final EmergencyCallState current = state;
    final bool canStart =
        current is EmergencyCallPreparingState ||
        current is EmergencyCallFailedState ||
        current is EmergencyCallPermissionDeniedState;
    if (!canStart) return;

    final int attempt = ++_attempt;
    _resetCall();
    emit(const EmergencyCallPreparingState());

    if (!await requestPermissions()) {
      if (attempt == _attempt && !isClosed) {
        emit(const EmergencyCallPermissionDeniedState());
      }
      return;
    }

    // Connect first so a fast accept isn't missed.
    await _connectHub();
    if (attempt != _attempt || isClosed) return;

    final result = await _createCall(CreateCallSendModel(doctorId: doctorId));
    final CallDetailModel? call = _rightOrNull(result);

    if (call != null && (_cancelRequested || isClosed || attempt != _attempt)) {
      // The patient left while the call was being created.
      unawaited(_cancelOnServer(call.id));
      return;
    }
    if (attempt != _attempt || isClosed) return;

    final ErrorApiModel? error = _leftOrNull(result);
    if (error != null || call == null) {
      emit(_createFailure(error));
      return;
    }

    _call = call;
    emit(EmergencyCallRingingState(call));
    _startRingingTimers();

    for (final CallHubEventModel early in _takeEarlyEvents(call.id)) {
      add(_EmergencyCallHubEventReceived(early));
    }
    if (call.status != CallStatus.pending) {
      await _applyStatus(call, emit);
    }
  }

  Future<void> _onCancel(
    CancelEmergencyCallEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final EmergencyCallState current = state;
    if (current is EmergencyCallRingingState ||
        current is EmergencyCallConnectingState) {
      _stopRingingTimers();
      final CallDetailModel? call = _call;
      if (call != null && !_closedOnServer) {
        unawaited(_cancelOnServer(call.id));
      }
      emit(const EmergencyCallClosedState());
    } else if (current is EmergencyCallPreparingState) {
      // _onStart cancels the call once it's created.
      _cancelRequested = true;
      emit(const EmergencyCallClosedState());
    } else if (current is EmergencyCallFailedState ||
        current is EmergencyCallPermissionDeniedState) {
      emit(const EmergencyCallClosedState());
    }
  }

  Future<void> _onRefresh(
    RefreshEmergencyCallStatusEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final CallDetailModel? call = _call;
    if (call == null || !_isLive) return;
    final CallDetailModel? latest = _rightOrNull(await _getCall(call.id));
    if (latest == null || latest.id != _call?.id || !_isLive) return;
    await _applyStatus(latest, emit);
  }

  Future<void> _onHubEvent(
    _EmergencyCallHubEventReceived received,
    Emitter<EmergencyCallState> emit,
  ) async {
    final CallHubEventModel event = received.event;
    final CallDetailModel? call = _call;
    if (call == null) {
      if (state is EmergencyCallPreparingState) _earlyEvents.add(event);
      return;
    }
    if (event.callId != call.id) return;

    final EmergencyCallState current = state;
    switch (event.type) {
      case CallHubEventType.incomingCall:
      case CallHubEventType.callCancelled:
        break; // Sent to the doctor only.
      case CallHubEventType.callAccepted:
        if (current is EmergencyCallRingingState) await _connect(emit);
      case CallHubEventType.callRejected:
        if (current is EmergencyCallRingingState) {
          _fail(emit, EmergencyCallFailure.rejected);
        }
      case CallHubEventType.callMissed:
        if (current is EmergencyCallRingingState) {
          _fail(emit, EmergencyCallFailure.missed);
        }
      case CallHubEventType.callEnded:
        if (current is EmergencyCallInCallState ||
            current is EmergencyCallConnectingState) {
          await _finish(emit);
        }
      case CallHubEventType.participantLeft:
        if (current is EmergencyCallInCallState) {
          emit(current.copyWith(isDoctorDisconnected: true));
        }
      case CallHubEventType.participantJoined:
        if (current is EmergencyCallInCallState) {
          emit(current.copyWith(isDoctorDisconnected: false));
        }
    }
  }

  Future<void> _onRoomJoined(
    EmergencyCallRoomJoinedEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final CallDetailModel? call = _call;
    if (call == null || state is! EmergencyCallInCallState || _joinedRoom) {
      return;
    }
    _joinedRoom = true;
    final ErrorApiModel? error = _leftOrNull(await _joinCall(call.id));
    if (error?.apiErrorCode == CallApiErrorCodes.callNotJoinable) {
      // The call ended before we got in.
      add(const RefreshEmergencyCallStatusEvent());
    }
  }

  void _onRoomLoginFailed(
    EmergencyCallRoomLoginFailedEvent event,
    Emitter<EmergencyCallState> emit,
  ) {
    if (state is EmergencyCallInCallState) {
      _fail(emit, EmergencyCallFailure.connectionFailed);
    }
  }

  Future<void> _onLocalHangUp(
    EmergencyCallLocalHangUpEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final CallDetailModel? call = _call;
    if (call == null || state is! EmergencyCallInCallState) return;
    _closedOnServer = true;
    final CallDetailModel? ended =
        _rightOrNull(await _endCall(call.id)) ??
        _rightOrNull(await _getCall(call.id));
    if (isClosed || state is! EmergencyCallInCallState) return;
    emit(EmergencyCallEndedState(call: ended ?? call));
  }

  Future<void> _onRemoteHangUp(
    EmergencyCallRemoteHangUpEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final CallDetailModel? call = _call;
    if (call == null || state is! EmergencyCallInCallState) return;
    // Zego reports this when the doctor leaves the room, which can be a
    // dropped connection. Only end when the server says the call is over.
    final CallDetailModel? latest = _rightOrNull(await _getCall(call.id));
    final EmergencyCallState current = state;
    if (current is! EmergencyCallInCallState) return;
    if (latest != null && latest.status.isFinished) {
      _closedOnServer = true;
      emit(EmergencyCallEndedState(call: latest));
    } else {
      emit(current.copyWith(isDoctorDisconnected: true));
    }
  }

  Future<void> _onSubmitReview(
    SubmitEmergencyCallReviewEvent event,
    Emitter<EmergencyCallState> emit,
  ) async {
    final EmergencyCallState current = state;
    if (current is! EmergencyCallEndedState ||
        current.reviewStatus != EmergencyCallReviewStatus.idle) {
      return;
    }
    emit(current.copyWith(reviewStatus: EmergencyCallReviewStatus.submitting));

    final result = await _submitReview(
      SubmitReviewSendModel(
        doctorId: doctorId,
        rating: event.rating,
        comment: event.comment,
      ),
    );
    final EmergencyCallState latest = state;
    if (latest is! EmergencyCallEndedState) return;

    final ErrorApiModel? error = _leftOrNull(result);
    if (error == null) {
      emit(latest.copyWith(reviewStatus: EmergencyCallReviewStatus.submitted));
    } else if (error.apiErrorCode == CallApiErrorCodes.reviewAlreadySubmitted) {
      emit(
        latest.copyWith(
          reviewStatus: EmergencyCallReviewStatus.alreadySubmitted,
        ),
      );
    } else {
      emit(
        latest.copyWith(
          reviewStatus: EmergencyCallReviewStatus.idle,
          reviewErrorMessage: error.message,
          isReviewErrorLocalizationKey: error.isMessageLocalizationKey,
        ),
      );
    }
  }

  /// A fresh token for Zego's `onTokenExpired`, or null if it can't be had.
  Future<String?> renewToken() async {
    final CallDetailModel? call = _call;
    if (call == null) return null;
    return _rightOrNull(await _getCallToken(call.id))?.token;
  }

  /// Applies a status read from the server.
  Future<void> _applyStatus(
    CallDetailModel latest,
    Emitter<EmergencyCallState> emit,
  ) async {
    _call = latest;
    final EmergencyCallState current = state;
    final bool isWaiting =
        current is EmergencyCallRingingState ||
        current is EmergencyCallConnectingState;

    switch (latest.status) {
      case CallStatus.pending:
      case CallStatus.unknown:
        break;
      case CallStatus.accepted:
      case CallStatus.active:
        if (current is EmergencyCallRingingState) await _connect(emit);
      case CallStatus.rejected:
        if (isWaiting) _fail(emit, EmergencyCallFailure.rejected);
      case CallStatus.missed:
        if (isWaiting) _fail(emit, EmergencyCallFailure.missed);
      case CallStatus.cancelled:
        if (isWaiting) _fail(emit, EmergencyCallFailure.cancelled);
      case CallStatus.completed:
        if (isWaiting || current is EmergencyCallInCallState) {
          _closedOnServer = true;
          _stopRingingTimers();
          emit(EmergencyCallEndedState(call: latest));
        }
    }
  }

  /// The doctor accepted: fetch the token and enter the call.
  Future<void> _connect(Emitter<EmergencyCallState> emit) async {
    final CallDetailModel? call = _call;
    if (call == null) return;
    _stopRingingTimers();
    emit(EmergencyCallConnectingState(call));

    final result = await _getCallToken(call.id);
    if (isClosed || state is! EmergencyCallConnectingState) return;

    final CallTokenModel? token = _rightOrNull(result);
    if (token != null) {
      emit(EmergencyCallInCallState(call: _call ?? call, token: token));
      return;
    }

    final ErrorApiModel? error = _leftOrNull(result);
    switch (error?.apiErrorCode) {
      case CallApiErrorCodes.zegoTokenUnavailable:
        _fail(emit, EmergencyCallFailure.tokenUnavailable);
      case CallApiErrorCodes.callNotJoinable:
        // The status moved on, e.g. the doctor cancelled after accepting.
        final CallDetailModel? latest = _rightOrNull(await _getCall(call.id));
        if (state is! EmergencyCallConnectingState) return;
        if (latest != null && latest.status.isFinished) {
          await _applyStatus(latest, emit);
        } else {
          _fail(emit, EmergencyCallFailure.connectionFailed);
        }
      default:
        if (error != null) {
          emit(EmergencyCallFailedState.fromError(error));
        } else {
          _fail(emit, EmergencyCallFailure.connectionFailed);
        }
    }
  }

  /// The doctor ended the call.
  Future<void> _finish(Emitter<EmergencyCallState> emit) async {
    final CallDetailModel? call = _call;
    if (call == null) return;
    _closedOnServer = true;
    final CallDetailModel? latest = _rightOrNull(await _getCall(call.id));
    if (isClosed || state is EmergencyCallEndedState) return;
    emit(EmergencyCallEndedState(call: latest ?? call));
  }

  void _fail(Emitter<EmergencyCallState> emit, EmergencyCallFailure failure) {
    _stopRingingTimers();
    emit(EmergencyCallFailedState(failure));
  }

  EmergencyCallFailedState _createFailure(ErrorApiModel? error) {
    switch (error?.apiErrorCode) {
      case CallApiErrorCodes.callAlreadyActive:
        return const EmergencyCallFailedState(
          EmergencyCallFailure.alreadyActive,
        );
      case CallApiErrorCodes.doctorNotEligible:
        return const EmergencyCallFailedState(
          EmergencyCallFailure.doctorNotEligible,
        );
    }
    return error == null
        ? const EmergencyCallFailedState(EmergencyCallFailure.connectionFailed)
        : EmergencyCallFailedState.fromError(error);
  }

  /// Cancels a pending call; ends it if the doctor accepted meanwhile.
  Future<void> _cancelOnServer(String callId) async {
    _closedOnServer = true;
    final ErrorApiModel? error = _leftOrNull(await _cancelCall(callId));
    if (error?.apiErrorCode == CallApiErrorCodes.callNotCancellable) {
      await _endCall(callId);
    }
  }

  Future<void> _connectHub() async {
    _hubSubscription ??= hubService.events.listen(
      (event) => add(_EmergencyCallHubEventReceived(event)),
    );
    _reconnectSubscription ??= hubService.reconnected.listen(
      (_) => add(const RefreshEmergencyCallStatusEvent()),
    );
    try {
      await hubService.connect();
      _hubConnected = true;
    } catch (_) {
      // Fall back to polling the call status.
      _hubConnected = false;
    }
  }

  void _startRingingTimers() {
    _stopRingingTimers();
    _missedCheckTimer = Timer(missedCheckDelay, _startPolling);
    if (!_hubConnected) _startPolling();
  }

  void _startPolling() {
    if (isClosed || _pollTimer != null) return;
    add(const RefreshEmergencyCallStatusEvent());
    _pollTimer = Timer.periodic(pollInterval, (_) {
      if (!isClosed) add(const RefreshEmergencyCallStatusEvent());
    });
  }

  void _stopRingingTimers() {
    _missedCheckTimer?.cancel();
    _missedCheckTimer = null;
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  void _resetCall() {
    _stopRingingTimers();
    _call = null;
    _cancelRequested = false;
    _joinedRoom = false;
    _closedOnServer = false;
    _earlyEvents.clear();
  }

  List<CallHubEventModel> _takeEarlyEvents(String callId) {
    final List<CallHubEventModel> matching = _earlyEvents
        .where((event) => event.callId == callId)
        .toList();
    _earlyEvents.clear();
    return matching;
  }

  bool get _isLive =>
      state is EmergencyCallRingingState ||
      state is EmergencyCallConnectingState ||
      state is EmergencyCallInCallState;

  static R? _rightOrNull<R>(Either<ErrorApiModel, R> result) =>
      result.fold((_) => null, (value) => value);

  static ErrorApiModel? _leftOrNull<R>(Either<ErrorApiModel, R> result) =>
      result.fold((error) => error, (_) => null);

  @override
  Future<void> close() async {
    final CallDetailModel? call = _call;
    final EmergencyCallState current = state;
    if (call != null && !_closedOnServer) {
      if (current is EmergencyCallRingingState) {
        unawaited(_cancelOnServer(call.id));
      } else if (current is EmergencyCallConnectingState ||
          current is EmergencyCallInCallState) {
        // Leaving keeps the call open so the patient could rejoin.
        unawaited(_leaveCall(call.id));
      }
    }
    _stopRingingTimers();
    await _hubSubscription?.cancel();
    await _reconnectSubscription?.cancel();
    unawaited(hubService.disconnect().catchError((_) {}));
    return super.close();
  }
}
