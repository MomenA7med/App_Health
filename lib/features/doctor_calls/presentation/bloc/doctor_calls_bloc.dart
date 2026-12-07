import 'dart:async';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/call_push/data/datasources/call_ringer.dart';
import 'package:app_health/features/doctor_calls/domain/usecases/accept_call_use_case.dart';
import 'package:app_health/features/doctor_calls/domain/usecases/get_my_calls_use_case.dart';
import 'package:app_health/features/doctor_calls/domain/usecases/reject_call_use_case.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_doctor_call_repository.dart';
import 'package:app_health/features/emergency_call/domain/usecases/end_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/get_call_token_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/get_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/join_call_use_case.dart';
import 'package:app_health/features/emergency_call/domain/usecases/leave_call_use_case.dart';
import 'package:app_health/features/emergency_call/presentation/bloc/emergency_call_bloc.dart'
    show CallPermissionRequester;
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'doctor_calls_event.dart';
part 'doctor_calls_state.dart';

/// The doctor side of the call flow: waits for calls, answers them and runs
/// the consultation.
class DoctorCallsBloc extends Bloc<DoctorCallsEvent, DoctorCallsState> {
  final BaseCallHubService hubService;
  final CallPermissionRequester requestPermissions;

  /// The system call screen, or null to ring inside the app only.
  final BaseCallRinger? ringer;

  /// Backs up the hub, which sends no push when it is disconnected.
  final Duration pollInterval;

  final GetMyCallsUseCase _getMyCalls;
  final GetCallUseCase _getCall;
  final AcceptCallUseCase _acceptCall;
  final RejectCallUseCase _rejectCall;
  final GetCallTokenUseCase _getCallToken;
  final JoinCallUseCase _joinCall;
  final LeaveCallUseCase _leaveCall;
  final EndCallUseCase _endCall;

  DoctorCallsBloc({
    required BaseDoctorCallRepository repository,
    required this.hubService,
    required this.requestPermissions,
    this.ringer,
    this.pollInterval = const Duration(seconds: 5),
  }) : _getMyCalls = GetMyCallsUseCase(repository),
       _getCall = GetCallUseCase(repository),
       _acceptCall = AcceptCallUseCase(repository),
       _rejectCall = RejectCallUseCase(repository),
       _getCallToken = GetCallTokenUseCase(repository),
       _joinCall = JoinCallUseCase(repository),
       _leaveCall = LeaveCallUseCase(repository),
       _endCall = EndCallUseCase(repository),
       super(const DoctorCallsWaitingState()) {
    on<StartDoctorCallsEvent>(_onStart);
    on<RefreshDoctorCallsEvent>(_onRefresh);
    on<_DoctorCallHubEventReceived>(_onHubEvent);
    on<AcceptDoctorCallEvent>(_onAccept);
    on<RejectDoctorCallEvent>(_onReject);
    on<DoctorCallRoomJoinedEvent>(_onRoomJoined);
    on<DoctorCallRoomLoginFailedEvent>(_onRoomLoginFailed);
    on<DoctorCallLocalHangUpEvent>(_onLocalHangUp);
    on<DoctorCallRemoteHangUpEvent>(_onRemoteHangUp);
    on<_DoctorCallRingerEventReceived>(_onRingerEvent);
  }

  /// Calls already answered here, so a late response can't show them again.
  final Set<String> _handledCallIds = {};
  StreamSubscription<CallHubEventModel>? _hubSubscription;
  StreamSubscription<void>? _reconnectSubscription;
  Timer? _pollTimer;
  StreamSubscription<CallRingerEvent>? _ringerSubscription;

  /// A call accepted on the system screen that isn't shown here yet.
  String? _answeredCallId;
  bool _isLive = false;
  bool _isRefreshing = false;
  bool _joinedRoom = false;

  Future<void> _onStart(
    StartDoctorCallsEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    if (_pollTimer != null) return;
    _hubSubscription = hubService.events.listen(
      (hubEvent) => add(_DoctorCallHubEventReceived(hubEvent)),
    );
    _reconnectSubscription = hubService.reconnected.listen(
      (_) => add(const RefreshDoctorCallsEvent()),
    );
    _ringerSubscription = ringer?.events.listen(
      (ringerEvent) => add(_DoctorCallRingerEventReceived(ringerEvent)),
    );
    _pollTimer = Timer.periodic(pollInterval, (_) {
      if (!isClosed) add(const RefreshDoctorCallsEvent());
    });
    // Accepting may be what opened the app.
    final String? acceptedCallId = await _ring<String?>(
      (r) => r.acceptedCallId(),
    );
    if (isClosed) return;
    if (acceptedCallId != null) {
      add(
        _DoctorCallRingerEventReceived(
          CallRingerEvent(CallRingerAction.accepted, acceptedCallId),
        ),
      );
    }
    add(const RefreshDoctorCallsEvent());
  }

  Future<void> _onRingerEvent(
    _DoctorCallRingerEventReceived received,
    Emitter<DoctorCallsState> emit,
  ) async {
    final CallRingerEvent event = received.event;
    // Server ids and system call ids may differ in letter case.
    final bool isCurrent =
        _currentCallId?.toLowerCase() == event.callId.toLowerCase();
    final DoctorCallsState current = state;
    switch (event.action) {
      case CallRingerAction.accepted:
        if (current is DoctorCallIncomingState && isCurrent) {
          add(const AcceptDoctorCallEvent());
          return;
        }
        if (current is! DoctorCallsWaitingState) return;
        _answeredCallId = event.callId;
        await _showAnsweredCall(emit);
      // The server is told about a decline by CallPushService.
      case CallRingerAction.declined:
      case CallRingerAction.ended:
        if (!isCurrent) return;
        if (current is DoctorCallIncomingState && !current.isOngoing) {
          _backToWaiting(emit, DoctorCallNotice.rejected);
        } else if (current is DoctorInCallState) {
          add(const DoctorCallLocalHangUpEvent());
        }
    }
  }

  Future<void> _showAnsweredCall(Emitter<DoctorCallsState> emit) async {
    final String? callId = _answeredCallId;
    if (callId == null) return;
    final CallDetailModel? call = _rightOrNull(await _getCall(callId));
    // Without an answer from the server, the next refresh tries again.
    if (call == null || _answeredCallId != callId) return;
    // A refresh may have put the same call on screen in the meantime.
    final DoctorCallsState current = state;
    final bool isShown =
        current is DoctorCallIncomingState &&
        current.call.id.toLowerCase() == callId.toLowerCase();
    if (current is! DoctorCallsWaitingState && !isShown) return;
    _answeredCallId = null;
    if (call.status.isFinished) {
      await _ring((r) => r.dismiss(callId));
      emit(
        DoctorCallsWaitingState(
          isLive: _isLive,
          notice: _noticeFor(call.status),
        ),
      );
      return;
    }
    emit(DoctorCallIncomingState(call, isOngoing: call.status.isJoinable));
    add(const AcceptDoctorCallEvent());
  }

  /// A failing system call screen must not break the in-app flow.
  Future<T?> _ring<T>(Future<T> Function(BaseCallRinger ringer) action) async {
    final BaseCallRinger? current = ringer;
    if (current == null) return null;
    try {
      return await action(current);
    } catch (_) {
      return null;
    }
  }

  Future<void> _onRefresh(
    RefreshDoctorCallsEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    try {
      await _connectHub();
      if (isClosed) return;
      final DoctorCallsState current = state;
      switch (current) {
        case DoctorCallsWaitingState():
          if (current.isLive != _isLive) {
            emit(
              DoctorCallsWaitingState(isLive: _isLive, notice: current.notice),
            );
          }
          if (_answeredCallId != null) {
            await _showAnsweredCall(emit);
          } else {
            await _lookForCalls(emit);
          }
        case DoctorCallIncomingState():
          await _checkCall(current.call.id, emit);
        case DoctorInCallState():
          await _checkCall(current.call.id, emit);
        case DoctorCallConnectingState():
          break;
      }
    } finally {
      _isRefreshing = false;
    }
  }

  Future<void> _onHubEvent(
    _DoctorCallHubEventReceived received,
    Emitter<DoctorCallsState> emit,
  ) async {
    final CallHubEventModel event = received.event;
    final DoctorCallsState current = state;

    if (event.type == CallHubEventType.incomingCall) {
      if (current is! DoctorCallsWaitingState) return;
      final CallDetailModel? call = _rightOrNull(await _getCall(event.callId));
      if (call == null ||
          call.status != CallStatus.pending ||
          state is! DoctorCallsWaitingState ||
          _handledCallIds.contains(call.id)) {
        return;
      }
      emit(DoctorCallIncomingState(call));
      await _showRinging(call);
      return;
    }

    if (event.callId != _currentCallId) return;
    switch (event.type) {
      case CallHubEventType.callCancelled:
        _backToWaiting(emit, DoctorCallNotice.cancelled);
      case CallHubEventType.callMissed:
        _backToWaiting(emit, DoctorCallNotice.missed);
      case CallHubEventType.callEnded:
        _backToWaiting(emit, DoctorCallNotice.ended);
      case CallHubEventType.participantLeft:
        if (current is DoctorInCallState) {
          emit(current.copyWith(isPatientDisconnected: true));
        }
      case CallHubEventType.participantJoined:
        if (current is DoctorInCallState) {
          emit(current.copyWith(isPatientDisconnected: false));
        }
      case CallHubEventType.incomingCall:
      case CallHubEventType.callAccepted:
      case CallHubEventType.callRejected:
        break;
    }
  }

  Future<void> _onAccept(
    AcceptDoctorCallEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorCallIncomingState) return;
    final CallDetailModel call = current.call;
    // Leave the incoming state at once so a second tap does nothing.
    emit(DoctorCallConnectingState(call));
    await _ring((r) => r.answered(call.id));

    if (!await requestPermissions()) {
      if (_isConnecting(call.id)) {
        emit(
          DoctorCallIncomingState(
            call,
            isOngoing: current.isOngoing,
            isPermissionDenied: true,
          ),
        );
      }
      return;
    }
    if (!_isConnecting(call.id)) return;

    if (!current.isOngoing) {
      final ErrorApiModel? error = _leftOrNull(await _acceptCall(call.id));
      if (!_isConnecting(call.id)) return;
      if (error != null) {
        await _recover(call.id, emit);
        return;
      }
    }

    final CallTokenModel? token = _rightOrNull(await _getCallToken(call.id));
    if (!_isConnecting(call.id)) return;
    if (token == null) {
      await _endCall(call.id);
      if (_isConnecting(call.id)) {
        _backToWaiting(emit, DoctorCallNotice.connectionFailed);
      }
      return;
    }
    _joinedRoom = false;
    emit(DoctorInCallState(call: call, token: token));
  }

  Future<void> _onReject(
    RejectDoctorCallEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorCallIncomingState) return;
    final String callId = current.call.id;
    _backToWaiting(
      emit,
      current.isOngoing ? DoctorCallNotice.ended : DoctorCallNotice.rejected,
    );
    if (current.isOngoing) {
      await _endCall(callId);
    } else {
      await _rejectCall(callId);
    }
  }

  Future<void> _onRoomJoined(
    DoctorCallRoomJoinedEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorInCallState || _joinedRoom) return;
    _joinedRoom = true;
    await _ring((r) => r.connected(current.call.id));
    await _joinCall(current.call.id);
  }

  Future<void> _onRoomLoginFailed(
    DoctorCallRoomLoginFailedEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorInCallState) return;
    _backToWaiting(emit, DoctorCallNotice.connectionFailed);
    await _endCall(current.call.id);
  }

  Future<void> _onLocalHangUp(
    DoctorCallLocalHangUpEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorInCallState) return;
    _backToWaiting(emit, DoctorCallNotice.ended);
    await _endCall(current.call.id);
  }

  Future<void> _onRemoteHangUp(
    DoctorCallRemoteHangUpEvent event,
    Emitter<DoctorCallsState> emit,
  ) async {
    final DoctorCallsState current = state;
    if (current is! DoctorInCallState) return;
    // Zego also reports this for a dropped connection, so ask the server.
    final CallDetailModel? latest = _rightOrNull(
      await _getCall(current.call.id),
    );
    final DoctorCallsState now = state;
    if (now is! DoctorInCallState || now.call.id != current.call.id) return;
    if (latest != null && latest.status.isFinished) {
      _backToWaiting(emit, DoctorCallNotice.ended);
    } else {
      emit(now.copyWith(isPatientDisconnected: true));
    }
  }

  /// A fresh token for Zego's `onTokenExpired`, or null if it can't be had.
  Future<String?> renewToken() async {
    final String? callId = _currentCallId;
    if (callId == null) return null;
    return _rightOrNull(await _getCallToken(callId))?.token;
  }

  /// Shows a pending call, or one left accepted or active.
  Future<void> _lookForCalls(Emitter<DoctorCallsState> emit) async {
    for (final CallStatus status in [
      CallStatus.pending,
      CallStatus.accepted,
      CallStatus.active,
    ]) {
      final List<CallDetailModel> calls =
          _rightOrNull(await _getMyCalls(status)) ?? const [];
      if (state is! DoctorCallsWaitingState) return;
      for (final CallDetailModel call in calls) {
        if (_handledCallIds.contains(call.id)) continue;
        emit(DoctorCallIncomingState(call, isOngoing: status.isJoinable));
        if (!status.isJoinable) await _showRinging(call);
        return;
      }
    }
  }

  /// Leaves the current call if the server says it moved on.
  Future<void> _checkCall(String callId, Emitter<DoctorCallsState> emit) async {
    final CallDetailModel? latest = _rightOrNull(await _getCall(callId));
    final DoctorCallsState current = state;
    if (latest == null || _currentCallId != callId) return;
    if (latest.status.isFinished) {
      _backToWaiting(emit, _noticeFor(latest.status));
    } else if (current is DoctorCallIncomingState &&
        !current.isOngoing &&
        latest.status.isJoinable) {
      emit(DoctorCallIncomingState(latest, isOngoing: true));
    }
  }

  /// Accepting failed: the call was cancelled, missed or already answered.
  Future<void> _recover(String callId, Emitter<DoctorCallsState> emit) async {
    final CallDetailModel? latest = _rightOrNull(await _getCall(callId));
    if (!_isConnecting(callId)) return;
    if (latest != null && latest.status.isFinished) {
      _backToWaiting(emit, _noticeFor(latest.status));
    } else if (latest != null) {
      // Still open: show it again so the doctor can retry.
      emit(
        DoctorCallIncomingState(latest, isOngoing: latest.status.isJoinable),
      );
    } else {
      emit(
        DoctorCallsWaitingState(
          isLive: _isLive,
          notice: DoctorCallNotice.connectionFailed,
        ),
      );
    }
  }

  DoctorCallNotice _noticeFor(CallStatus status) => switch (status) {
    CallStatus.cancelled => DoctorCallNotice.cancelled,
    CallStatus.missed => DoctorCallNotice.missed,
    CallStatus.rejected => DoctorCallNotice.rejected,
    _ => DoctorCallNotice.ended,
  };

  void _backToWaiting(Emitter<DoctorCallsState> emit, DoctorCallNotice notice) {
    final String? callId = _currentCallId;
    if (callId != null) {
      _handledCallIds.add(callId);
      unawaited(_ring((r) => r.dismiss(callId)));
    }
    emit(DoctorCallsWaitingState(isLive: _isLive, notice: notice));
  }

  Future<void> _showRinging(CallDetailModel call) => _ring(
    (r) => r.show(callId: call.id, callerName: call.patient?.name ?? ''),
  );

  Future<void> _connectHub() async {
    try {
      // Does nothing while already connected.
      await hubService.connect();
      _isLive = true;
    } catch (_) {
      _isLive = false;
    }
  }

  String? get _currentCallId => switch (state) {
    DoctorCallsWaitingState() => null,
    DoctorCallIncomingState(:final call) => call.id,
    DoctorCallConnectingState(:final call) => call.id,
    DoctorInCallState(:final call) => call.id,
  };

  bool _isConnecting(String callId) =>
      !isClosed &&
      state is DoctorCallConnectingState &&
      _currentCallId == callId;

  static R? _rightOrNull<R>(Either<ErrorApiModel, R> result) =>
      result.fold((_) => null, (value) => value);

  static ErrorApiModel? _leftOrNull<R>(Either<ErrorApiModel, R> result) =>
      result.fold((error) => error, (_) => null);

  @override
  Future<void> close() async {
    final DoctorCallsState current = state;
    if (current is DoctorCallConnectingState || current is DoctorInCallState) {
      unawaited(_leaveCall(_currentCallId!));
    }
    _pollTimer?.cancel();
    await _ringerSubscription?.cancel();
    await _hubSubscription?.cancel();
    await _reconnectSubscription?.cancel();
    unawaited(hubService.disconnect().catchError((_) {}));
    return super.close();
  }
}
