import 'package:app_health/features/my_requests/data/datasources/my_requests_api_manager.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';

class MyRequestsRepository implements BaseMyRequestsRepository {
  final MyRequestsApiManager apiManager;

  MyRequestsRepository(this.apiManager);

  @override
  Future<MyRequestsResponseModel> getMyRequests(
    MyRequestsSendModel sendModel,
  ) async {
    late MyRequestsResponseModel responseModel;
    await apiManager.getMyRequestsApi(
      sendModel,
      (response) => responseModel = response,
      (error) => throw error,
    );
    return responseModel;
  }

  @override
  Future<RequestDetailsResponseModel> getRequestDetails(
    String requestId,
  ) async {
    late RequestDetailsResponseModel responseModel;
    await apiManager.getRequestDetailsApi(
      requestId,
      (response) => responseModel = response,
      (error) => throw error,
    );
    return responseModel;
  }

  @override
  Future<RequestReplyResponseModel> getRequestReply(
    String requestId,
    String targetId,
  ) async {
    late RequestReplyResponseModel responseModel;
    await apiManager.getRequestReplyApi(
      requestId,
      targetId,
      (response) => responseModel = response,
      (error) => throw error,
    );
    return responseModel;
  }

  @override
  Future<RequestConfirmationResponseModel> confirmRequestTarget(
    String requestId,
    String targetId,
  ) async {
    late RequestConfirmationResponseModel responseModel;
    await apiManager.confirmRequestTargetApi(
      requestId,
      targetId,
      (response) => responseModel = response,
      (error) => throw error,
    );
    return responseModel;
  }

  @override
  Future<RequestCancellationResponseModel> cancelRequest(
    String requestId,
  ) async {
    late RequestCancellationResponseModel responseModel;
    await apiManager.cancelRequestApi(
      requestId,
      (response) => responseModel = response,
      (error) => throw error,
    );
    return responseModel;
  }
}
