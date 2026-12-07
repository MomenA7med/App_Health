import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';

abstract class BaseEmergencyCallRepository {
  Future<CallDetailModel> createCall(CreateCallSendModel sendModel);

  Future<CallDetailModel> getCall(String callId);

  Future<CallTokenModel> getCallToken(String callId);

  Future<CallDetailModel> joinCall(String callId);

  Future<CallDetailModel> leaveCall(String callId);

  Future<CallDetailModel> endCall(String callId);

  Future<CallDetailModel> cancelCall(String callId);

  Future<void> submitDoctorReview(SubmitReviewSendModel sendModel);
}
