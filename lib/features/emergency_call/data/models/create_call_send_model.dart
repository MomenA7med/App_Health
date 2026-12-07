class CreateCallSendModel {
  /// `EmergencyDoctorModel.id`, which is the catalog doctor id.
  final String doctorId;

  /// `Audio` or `Video`. Emergency consultations use `Video`.
  final String callType;

  const CreateCallSendModel({required this.doctorId, this.callType = 'Video'});

  Map<String, dynamic> toMap() => {'doctorId': doctorId, 'callType': callType};
}
