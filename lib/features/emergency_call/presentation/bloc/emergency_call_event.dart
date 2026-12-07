part of 'emergency_call_bloc.dart';

sealed class EmergencyCallEvent extends Equatable {
  const EmergencyCallEvent();

  @override
  List<Object?> get props => [];
}

/// Asks for permissions, connects to the hub and creates the call.
/// Also used by "Try again".
class StartEmergencyCallEvent extends EmergencyCallEvent {
  const StartEmergencyCallEvent();
}

/// The patient cancels while the call is still ringing.
class CancelEmergencyCallEvent extends EmergencyCallEvent {
  const CancelEmergencyCallEvent();
}

/// Re-reads the call status, e.g. after a hub reconnect or app resume.
class RefreshEmergencyCallStatusEvent extends EmergencyCallEvent {
  const RefreshEmergencyCallStatusEvent();
}

/// Zego logged in to the room.
class EmergencyCallRoomJoinedEvent extends EmergencyCallEvent {
  const EmergencyCallRoomJoinedEvent();
}

/// Zego couldn't log in to the room.
class EmergencyCallRoomLoginFailedEvent extends EmergencyCallEvent {
  const EmergencyCallRoomLoginFailedEvent();
}

/// The patient hung up in the Zego view.
class EmergencyCallLocalHangUpEvent extends EmergencyCallEvent {
  const EmergencyCallLocalHangUpEvent();
}

/// Zego reports the doctor hung up.
class EmergencyCallRemoteHangUpEvent extends EmergencyCallEvent {
  const EmergencyCallRemoteHangUpEvent();
}

class SubmitEmergencyCallReviewEvent extends EmergencyCallEvent {
  final int rating;
  final String comment;

  const SubmitEmergencyCallReviewEvent({
    required this.rating,
    required this.comment,
  });

  @override
  List<Object?> get props => [rating, comment];
}

class _EmergencyCallHubEventReceived extends EmergencyCallEvent {
  final CallHubEventModel event;

  const _EmergencyCallHubEventReceived(this.event);

  @override
  List<Object?> get props => [event];
}
