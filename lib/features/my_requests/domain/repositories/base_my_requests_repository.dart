import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';

abstract class BaseMyRequestsRepository {
  Future<MyRequestsResponseModel> getMyRequests(MyRequestsSendModel sendModel);

  Future<RequestDetailsResponseModel> getRequestDetails(String requestId);

  Future<RequestReplyResponseModel> getRequestReply(
    String requestId,
    String targetId,
  );

  Future<RequestConfirmationResponseModel> confirmRequestTarget(
    String requestId,
    String targetId,
  );

  Future<RequestCancellationResponseModel> cancelRequest(String requestId);
}
