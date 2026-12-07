import 'package:equatable/equatable.dart';

enum CallPushType {
  incomingCall('IncomingCall'),
  callCancelled('CallCancelled'),
  callMissed('CallMissed');

  final String apiValue;

  const CallPushType(this.apiValue);
}

/// The data of a call push, as agreed in docs/call-push-notifications-backend.md.
class CallPushModel extends Equatable {
  final CallPushType type;
  final String callId;
  final String patientName;
  final DateTime? expiresAt;

  const CallPushModel({
    required this.type,
    required this.callId,
    this.patientName = '',
    this.expiresAt,
  });

  /// Null for a push that isn't about a call.
  static CallPushModel? fromData(Map<String, dynamic> data) {
    final String callId = data['callId']?.toString().trim() ?? '';
    final String typeValue = data['type']?.toString().toLowerCase() ?? '';
    if (callId.isEmpty) return null;
    for (final CallPushType type in CallPushType.values) {
      if (type.apiValue.toLowerCase() != typeValue) continue;
      return CallPushModel(
        type: type,
        callId: callId,
        patientName: data['patientName']?.toString() ?? '',
        expiresAt: DateTime.tryParse(data['expiresAt']?.toString() ?? ''),
      );
    }
    return null;
  }

  /// A push delivered too late must not ring.
  bool isExpired(DateTime now) => expiresAt?.isBefore(now) ?? false;

  @override
  List<Object?> get props => [type, callId, patientName, expiresAt];
}
