import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:equatable/equatable.dart';

/// Zego credentials for one call, issued by `POST /api/calls/{id}/token`.
class CallTokenModel extends Equatable {
  final String callId;
  final int appId;
  final String roomId;

  /// The Zego user id (`u_<accountId>`). Pass it to Zego as returned.
  final String userId;
  final String token;
  final int tokenExpirationSeconds;

  const CallTokenModel({
    required this.callId,
    required this.appId,
    required this.roomId,
    required this.userId,
    required this.token,
    required this.tokenExpirationSeconds,
  });

  factory CallTokenModel.fromJson(Map<String, dynamic> json) {
    return CallTokenModel(
      callId: json['callId'] as String? ?? '',
      appId: parseApiInt(json['appId']),
      roomId: json['roomId'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      token: json['token'] as String? ?? '',
      tokenExpirationSeconds: parseApiInt(json['tokenExpirationSeconds']),
    );
  }

  /// Parses the `{success, code, message, data}` envelope.
  factory CallTokenModel.fromApiResponse(Map<String, dynamic> json) {
    return CallTokenModel.fromJson(
      json['data'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  List<Object?> get props => [
    callId,
    appId,
    roomId,
    userId,
    token,
    tokenExpirationSeconds,
  ];
}
