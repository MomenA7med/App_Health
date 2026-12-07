import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_call/data/datasources/emergency_call_api_manager.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_doctor_call_repository.dart';

class EmergencyCallRepository implements BaseDoctorCallRepository {
  final EmergencyCallApiManager apiManager;

  EmergencyCallRepository(this.apiManager);

  @override
  Future<CallDetailModel> createCall(CreateCallSendModel sendModel) {
    return _request(
      (success, fail) => apiManager.createCallApi(sendModel, success, fail),
    );
  }

  @override
  Future<CallDetailModel> getCall(String callId) {
    return _request(
      (success, fail) => apiManager.getCallApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> acceptCall(String callId) {
    return _request(
      (success, fail) => apiManager.acceptCallApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> rejectCall(String callId) {
    return _request(
      (success, fail) => apiManager.rejectCallApi(callId, success, fail),
    );
  }

  @override
  Future<List<CallDetailModel>> getMyCalls(CallStatus status) {
    return _request(
      (success, fail) => apiManager.getMyCallsApi(status, success, fail),
    );
  }

  @override
  Future<CallTokenModel> getCallToken(String callId) {
    return _request(
      (success, fail) => apiManager.getCallTokenApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> joinCall(String callId) {
    return _request(
      (success, fail) => apiManager.joinCallApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> leaveCall(String callId) {
    return _request(
      (success, fail) => apiManager.leaveCallApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> endCall(String callId) {
    return _request(
      (success, fail) => apiManager.endCallApi(callId, success, fail),
    );
  }

  @override
  Future<CallDetailModel> cancelCall(String callId) {
    return _request(
      (success, fail) => apiManager.cancelCallApi(callId, success, fail),
    );
  }

  @override
  Future<void> submitDoctorReview(SubmitReviewSendModel sendModel) {
    return _request<void>(
      (success, fail) => apiManager.submitDoctorReviewApi(
        sendModel,
        () => success(null),
        fail,
      ),
    );
  }

  /// Turns the api manager's success/fail callbacks into a Future.
  Future<T> _request<T>(
    Future<void> Function(
      void Function(T) success,
      void Function(ErrorApiModel) fail,
    )
    call,
  ) async {
    late T result;
    await call(
      (response) => result = response,
      (errorApiModel) => throw errorApiModel,
    );
    return result;
  }
}
