import 'package:equatable/equatable.dart';

/// Call status strings returned by the Calls API and the calls hub.
enum CallStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected'),
  active('Active'),
  completed('Completed'),
  cancelled('Cancelled'),
  missed('Missed'),
  unknown('');

  final String apiValue;

  const CallStatus(this.apiValue);

  static CallStatus fromApi(String? value) {
    final String normalized = value?.trim().toLowerCase() ?? '';
    return CallStatus.values.firstWhere(
      (status) =>
          status != CallStatus.unknown &&
          status.apiValue.toLowerCase() == normalized,
      orElse: () => CallStatus.unknown,
    );
  }

  /// The call has ended for good and can't be joined.
  bool get isFinished =>
      this == rejected ||
      this == completed ||
      this == cancelled ||
      this == missed;

  /// The backend issues a Zego token only in these states.
  bool get isJoinable => this == accepted || this == active;
}

/// Reads an int the API may send as a number or a numeric string.
int parseApiInt(dynamic value, {int fallback = 0}) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class CallPartyModel extends Equatable {
  final String id;
  final String role;
  final String name;
  final String? specializationTitle;

  const CallPartyModel({
    required this.id,
    required this.role,
    required this.name,
    this.specializationTitle,
  });

  factory CallPartyModel.fromJson(Map<String, dynamic> json) {
    return CallPartyModel(
      id: json['id'] as String? ?? '',
      role: json['role'] as String? ?? '',
      name: json['name'] as String? ?? '',
      specializationTitle: json['specializationTitle'] as String?,
    );
  }

  @override
  List<Object?> get props => [id, role, name, specializationTitle];
}

class CallDetailModel extends Equatable {
  final String id;
  final String roomId;
  final String patientId;
  final String doctorId;
  final String callType;
  final CallStatus status;
  final int durationInSeconds;
  final CallPartyModel? doctor;
  final CallPartyModel? patient;

  const CallDetailModel({
    required this.id,
    required this.roomId,
    required this.patientId,
    required this.doctorId,
    required this.callType,
    required this.status,
    required this.durationInSeconds,
    this.doctor,
    this.patient,
  });

  factory CallDetailModel.fromJson(Map<String, dynamic> json) {
    final dynamic doctor = json['doctor'];
    // History rows name the other side `otherParticipant`.
    final dynamic patient = json['patient'] ?? json['otherParticipant'];
    return CallDetailModel(
      id: json['id'] as String? ?? '',
      roomId: json['roomId'] as String? ?? '',
      patientId: json['patientId'] as String? ?? '',
      doctorId: json['doctorId'] as String? ?? '',
      callType: json['callType'] as String? ?? '',
      status: CallStatus.fromApi(json['status'] as String?),
      durationInSeconds: parseApiInt(json['durationInSeconds']),
      doctor: doctor is Map<String, dynamic>
          ? CallPartyModel.fromJson(doctor)
          : null,
      patient: patient is Map<String, dynamic>
          ? CallPartyModel.fromJson(patient)
          : null,
    );
  }

  /// Parses the `{success, code, message, data}` envelope.
  factory CallDetailModel.fromApiResponse(Map<String, dynamic> json) {
    return CallDetailModel.fromJson(
      json['data'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  List<Object?> get props => [
    id,
    roomId,
    patientId,
    doctorId,
    callType,
    status,
    durationInSeconds,
    doctor,
    patient,
  ];
}
