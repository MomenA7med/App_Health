part of 'doctor_calls_bloc.dart';

sealed class DoctorCallsEvent extends Equatable {
  const DoctorCallsEvent();

  @override
  List<Object?> get props => [];
}

/// Connects to the hub and starts watching for calls.
class StartDoctorCallsEvent extends DoctorCallsEvent {
  const StartDoctorCallsEvent();
}

/// Re-reads call statuses: on each poll, hub reconnect and app resume.
class RefreshDoctorCallsEvent extends DoctorCallsEvent {
  const RefreshDoctorCallsEvent();
}

/// Accepts the incoming call, or rejoins an ongoing one.
class AcceptDoctorCallEvent extends DoctorCallsEvent {
  const AcceptDoctorCallEvent();
}

/// Rejects the incoming call, or ends an ongoing one.
class RejectDoctorCallEvent extends DoctorCallsEvent {
  const RejectDoctorCallEvent();
}

class DoctorCallRoomJoinedEvent extends DoctorCallsEvent {
  const DoctorCallRoomJoinedEvent();
}

class DoctorCallRoomLoginFailedEvent extends DoctorCallsEvent {
  const DoctorCallRoomLoginFailedEvent();
}

class DoctorCallLocalHangUpEvent extends DoctorCallsEvent {
  const DoctorCallLocalHangUpEvent();
}

class DoctorCallRemoteHangUpEvent extends DoctorCallsEvent {
  const DoctorCallRemoteHangUpEvent();
}

class _DoctorCallRingerEventReceived extends DoctorCallsEvent {
  final CallRingerEvent event;

  const _DoctorCallRingerEventReceived(this.event);

  @override
  List<Object?> get props => [event.action, event.callId];
}

class _DoctorCallHubEventReceived extends DoctorCallsEvent {
  final CallHubEventModel event;

  const _DoctorCallHubEventReceived(this.event);

  @override
  List<Object?> get props => [event];
}
