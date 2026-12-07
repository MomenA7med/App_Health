import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:dio/dio.dart';

class EmergencyCallApiManager {
  final DioApiManager dioApiManager;

  EmergencyCallApiManager(this.dioApiManager);

  Future<void> createCallApi(
    CreateCallSendModel sendModel,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.calls, data: sendModel.toMap()),
      success,
      fail,
    );
  }

  Future<void> getCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.get(ApiUrls.callDetails(callId)),
      success,
      fail,
    );
  }

  Future<void> joinCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callJoin(callId)),
      success,
      fail,
    );
  }

  Future<void> leaveCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callLeave(callId)),
      success,
      fail,
    );
  }

  Future<void> endCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callEnd(callId)),
      success,
      fail,
    );
  }

  Future<void> cancelCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callCancel(callId)),
      success,
      fail,
    );
  }

  Future<void> acceptCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callAccept(callId)),
      success,
      fail,
    );
  }

  Future<void> rejectCallApi(
    String callId,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) {
    return _callDetailRequest(
      dioApiManager.dio.post(ApiUrls.callReject(callId)),
      success,
      fail,
    );
  }

  Future<void> getMyCallsApi(
    CallStatus status,
    void Function(List<CallDetailModel>) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(
          ApiUrls.myCalls,
          queryParameters: {
            'status': status.apiValue,
            'page': 1,
            'pageSize': 10,
          },
        )
        .then((response) {
          final data = (response.data as Map<String, dynamic>)['data'];
          final items = (data as Map<String, dynamic>?)?['items'];
          success([
            for (final item in items as List<dynamic>? ?? const [])
              CallDetailModel.fromJson(item as Map<String, dynamic>),
          ]);
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getCallTokenApi(
    String callId,
    void Function(CallTokenModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(ApiUrls.callToken(callId))
        .then((response) {
          success(
            CallTokenModel.fromApiResponse(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> submitDoctorReviewApi(
    SubmitReviewSendModel sendModel,
    void Function() success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(
          ApiUrls.doctorReviews(sendModel.doctorId),
          data: sendModel.toMap(),
        )
        .then((_) => success())
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> _callDetailRequest(
    Future<Response<dynamic>> request,
    void Function(CallDetailModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await request
        .then((response) {
          success(
            CallDetailModel.fromApiResponse(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }
}
