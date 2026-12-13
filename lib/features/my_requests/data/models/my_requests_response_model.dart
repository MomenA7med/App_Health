import 'package:app_health/features/core/data/models/meta/meta_api_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';

class MyRequestsResponseModel {
  final bool success;
  final String code;
  final String message;
  final List<RequestInboxItemModel> items;
  final MetaApiModel metaApiModel;

  MyRequestsResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.items,
    required this.metaApiModel,
  });

  factory MyRequestsResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>?;
    return MyRequestsResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      items:
          (data?['items'] as List<dynamic>?)
              ?.map(
                (item) => RequestInboxItemModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      metaApiModel: data != null
          ? MetaApiModel.fromJson(data)
          : MetaApiModel.emptyOne(),
    );
  }
}

class RequestInboxItemModel {
  final String id;
  final String orderNumber;
  final RequestType requestType;
  final String requestTypeLabel;
  final int targetsCount;
  final String targetsLabel;
  final RequestStatus status;
  final String statusLabel;
  final int repliesCount;
  final int unreadRepliesCount;
  final bool hasAttachments;
  final DateTime? createdAt;

  RequestInboxItemModel({
    required this.id,
    this.orderNumber = '',
    this.requestType = RequestType.prescription,
    this.requestTypeLabel = '',
    this.targetsCount = 0,
    this.targetsLabel = '',
    this.status = RequestStatus.pendingReplies,
    this.statusLabel = '',
    this.repliesCount = 0,
    this.unreadRepliesCount = 0,
    this.hasAttachments = false,
    this.createdAt,
  });

  factory RequestInboxItemModel.fromJson(Map<String, dynamic> json) {
    return RequestInboxItemModel(
      id: json['id'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      requestType: RequestType.fromApi(json['requestType']),
      requestTypeLabel: json['requestTypeLabel'] as String? ?? '',
      targetsCount: (json['targetsCount'] as num?)?.toInt() ?? 0,
      targetsLabel: json['targetsLabel'] as String? ?? '',
      status: RequestStatus.fromApi(json['status']),
      statusLabel: json['statusLabel'] as String? ?? '',
      repliesCount: (json['repliesCount'] as num?)?.toInt() ?? 0,
      unreadRepliesCount: (json['unreadRepliesCount'] as num?)?.toInt() ?? 0,
      hasAttachments: json['hasAttachments'] as bool? ?? false,
      createdAt: DateTime.tryParse(
        json['createdAtUtc'] as String? ?? '',
      )?.toLocal(),
    );
  }
}
