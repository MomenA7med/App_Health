import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/apis/api_urls.dart';
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';

class MyRequestsApiManager {
  final DioApiManager dioApiManager;

  MyRequestsApiManager(this.dioApiManager);

  Future<void> getMyRequestsApi(
    MyRequestsSendModel sendModel,
    void Function(MyRequestsResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.myRequests, queryParameters: sendModel.toMap())
        .then((response) {
          success(
            MyRequestsResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getRequestDetailsApi(
    String requestId,
    void Function(RequestDetailsResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.requestDetails(requestId))
        .then((response) {
          success(
            RequestDetailsResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> getRequestReplyApi(
    String requestId,
    String targetId,
    void Function(RequestReplyResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .get(ApiUrls.requestTargetReply(requestId, targetId))
        .then((response) {
          success(
            RequestReplyResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> confirmRequestTargetApi(
    String requestId,
    String targetId,
    void Function(RequestConfirmationResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(ApiUrls.requestTargetConfirm(requestId, targetId))
        .then((response) {
          success(
            RequestConfirmationResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }

  Future<void> cancelRequestApi(
    String requestId,
    void Function(RequestCancellationResponseModel) success,
    void Function(ErrorApiModel) fail,
  ) async {
    await dioApiManager.dio
        .post(ApiUrls.requestCancel(requestId))
        .then((response) {
          success(
            RequestCancellationResponseModel.fromJson(
              response.data as Map<String, dynamic>,
            ),
          );
        })
        .catchError((error) {
          fail(ErrorApiModel.identifyError(error: error));
        });
  }
}
