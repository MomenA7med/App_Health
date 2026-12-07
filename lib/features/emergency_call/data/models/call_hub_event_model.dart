import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:equatable/equatable.dart';

/// Events received from the `/hubs/calls` SignalR hub. `IncomingCall` and
/// `CallCancelled` go to the doctor.
enum CallHubEventType {
  incomingCall('IncomingCall'),
  callCancelled('CallCancelled'),
  callAccepted('CallAccepted'),
  callRejected('CallRejected'),
  callMissed('CallMissed'),
  callEnded('CallEnded'),
  participantJoined('ParticipantJoined'),
  participantLeft('ParticipantLeft');

  final String hubMethod;

  const CallHubEventType(this.hubMethod);
}

class CallHubEventModel extends Equatable {
  final CallHubEventType type;
  final String callId;
  final String roomId;
  final CallStatus status;

  const CallHubEventModel({
    required this.type,
    required this.callId,
    required this.roomId,
    required this.status,
  });

  factory CallHubEventModel.fromJson(
    CallHubEventType type,
    Map<String, dynamic> json,
  ) {
    return CallHubEventModel(
      type: type,
      callId: json['callId'] as String? ?? '',
      roomId: json['roomId'] as String? ?? '',
      status: CallStatus.fromApi(json['status'] as String?),
    );
  }

  /// Reads the first hub argument, or returns null if it isn't a payload.
  static CallHubEventModel? fromHubArguments(
    CallHubEventType type,
    List<Object?>? arguments,
  ) {
    final Object? payload = arguments?.isNotEmpty ?? false
        ? arguments!.first
        : null;
    if (payload is! Map) return null;
    return CallHubEventModel.fromJson(type, Map<String, dynamic>.from(payload));
  }

  @override
  List<Object?> get props => [type, callId, roomId, status];
}
