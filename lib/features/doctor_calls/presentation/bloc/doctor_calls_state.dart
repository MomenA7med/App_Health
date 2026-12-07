part of 'doctor_calls_bloc.dart';

/// Why the doctor is back on the waiting view.
enum DoctorCallNotice { ended, rejected, cancelled, missed, connectionFailed }

sealed class DoctorCallsState extends Equatable {
  const DoctorCallsState();

  @override
  List<Object?> get props => [];
}

class DoctorCallsWaitingState extends DoctorCallsState {
  /// False when the hub is unreachable and only polling is used.
  final bool isLive;
  final DoctorCallNotice? notice;

  const DoctorCallsWaitingState({this.isLive = true, this.notice});

  @override
  List<Object?> get props => [isLive, notice];
}

class DoctorCallIncomingState extends DoctorCallsState {
  final CallDetailModel call;

  /// The call was already accepted, e.g. before the app restarted.
  final bool isOngoing;

  /// Camera or microphone permission was refused.
  final bool isPermissionDenied;

  const DoctorCallIncomingState(
    this.call, {
    this.isOngoing = false,
    this.isPermissionDenied = false,
  });

  @override
  List<Object?> get props => [call, isOngoing, isPermissionDenied];
}

class DoctorCallConnectingState extends DoctorCallsState {
  final CallDetailModel call;

  const DoctorCallConnectingState(this.call);

  @override
  List<Object?> get props => [call];
}

class DoctorInCallState extends DoctorCallsState {
  final CallDetailModel call;
  final CallTokenModel token;
  final bool isPatientDisconnected;

  const DoctorInCallState({
    required this.call,
    required this.token,
    this.isPatientDisconnected = false,
  });

  DoctorInCallState copyWith({required bool isPatientDisconnected}) {
    return DoctorInCallState(
      call: call,
      token: token,
      isPatientDisconnected: isPatientDisconnected,
    );
  }

  @override
  List<Object?> get props => [call, token, isPatientDisconnected];
}
