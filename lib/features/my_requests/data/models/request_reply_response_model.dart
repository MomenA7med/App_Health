import 'package:app_health/features/my_requests/data/models/request_enums.dart';

class RequestReplyItemModel {
  final String id;
  final String name;
  final String unitOrQuantityLabel;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  RequestReplyItemModel({
    required this.id,
    this.name = '',
    this.unitOrQuantityLabel = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.lineTotal = 0,
  });

  factory RequestReplyItemModel.fromJson(Map<String, dynamic> json) {
    return RequestReplyItemModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      unitOrQuantityLabel: json['unitOrQuantityLabel'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0,
      lineTotal: (json['lineTotal'] as num?)?.toDouble() ?? 0,
    );
  }
}

List<RequestReplyItemModel> _parseItems(dynamic list) =>
    (list as List<dynamic>?)
        ?.map(
          (item) =>
              RequestReplyItemModel.fromJson(item as Map<String, dynamic>),
        )
        .toList() ??
    [];

class RequestReplyResponseModel {
  final bool success;
  final String code;
  final String message;
  final RequestReplyModel data;

  RequestReplyResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.data,
  });

  factory RequestReplyResponseModel.fromJson(Map<String, dynamic> json) {
    return RequestReplyResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      data: RequestReplyModel.fromJson(
        json['data'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

/// One facility's answer to a request (`GET .../targets/{id}/reply`).
class RequestReplyModel {
  final String requestId;
  final String targetId;
  final String orderNumber;
  final RequestType requestType;
  final RequestStatus requestStatus;
  final String name;
  final String branchName;
  final String? logoUrl;
  final TargetReplyStatus replyStatus;
  final String availabilityBadge;
  final String? availabilityDetail;
  final int availableItemsCount;
  final int totalRequestedItemsCount;
  final List<RequestReplyItemModel> items;
  final double totalAmount;
  final String currencyLabel;
  final bool isConfirmed;
  final bool canConfirm;

  RequestReplyModel({
    required this.requestId,
    required this.targetId,
    this.orderNumber = '',
    this.requestType = RequestType.prescription,
    this.requestStatus = RequestStatus.hasReplies,
    this.name = '',
    this.branchName = '',
    this.logoUrl,
    this.replyStatus = TargetReplyStatus.pending,
    this.availabilityBadge = '',
    this.availabilityDetail,
    this.availableItemsCount = 0,
    this.totalRequestedItemsCount = 0,
    this.items = const [],
    this.totalAmount = 0,
    this.currencyLabel = '',
    this.isConfirmed = false,
    this.canConfirm = false,
  });

  factory RequestReplyModel.fromJson(Map<String, dynamic> json) {
    return RequestReplyModel(
      requestId: json['requestId'] as String? ?? '',
      targetId: json['targetId'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      requestType: RequestType.fromApi(json['requestType']),
      requestStatus: RequestStatus.fromApi(json['requestStatus']),
      name: json['name'] as String? ?? '',
      branchName: json['branchName'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      replyStatus: TargetReplyStatus.fromApi(json['replyStatus']),
      availabilityBadge: json['availabilityBadge'] as String? ?? '',
      availabilityDetail: json['availabilityDetail'] as String?,
      availableItemsCount: (json['availableItemsCount'] as num?)?.toInt() ?? 0,
      totalRequestedItemsCount:
          (json['totalRequestedItemsCount'] as num?)?.toInt() ?? 0,
      items: _parseItems(json['items']),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      currencyLabel: json['currencyLabel'] as String? ?? '',
      isConfirmed: json['isConfirmed'] as bool? ?? false,
      canConfirm: json['canConfirm'] as bool? ?? false,
    );
  }
}

class RequestConfirmationResponseModel {
  final bool success;
  final String code;
  final String message;
  final RequestConfirmationModel data;

  RequestConfirmationResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.data,
  });

  factory RequestConfirmationResponseModel.fromJson(Map<String, dynamic> json) {
    return RequestConfirmationResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      data: RequestConfirmationModel.fromJson(
        json['data'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class RequestConfirmationModel {
  final String requestId;
  final String targetId;
  final String orderNumber;
  final RequestType requestType;
  final RequestStatus status;
  final String statusLabel;
  final String entityName;
  final String branchName;
  final String? logoUrl;
  final List<RequestReplyItemModel> confirmedItems;
  final double totalAmount;
  final String currencyLabel;
  final String message;

  RequestConfirmationModel({
    required this.requestId,
    required this.targetId,
    this.orderNumber = '',
    this.requestType = RequestType.prescription,
    this.status = RequestStatus.confirmed,
    this.statusLabel = '',
    this.entityName = '',
    this.branchName = '',
    this.logoUrl,
    this.confirmedItems = const [],
    this.totalAmount = 0,
    this.currencyLabel = '',
    this.message = '',
  });

  factory RequestConfirmationModel.fromJson(Map<String, dynamic> json) {
    return RequestConfirmationModel(
      requestId: json['requestId'] as String? ?? '',
      targetId: json['targetId'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      requestType: RequestType.fromApi(json['requestType']),
      status: RequestStatus.fromApi(json['status']),
      statusLabel: json['statusLabel'] as String? ?? '',
      entityName: json['entityName'] as String? ?? '',
      branchName: json['branchName'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      confirmedItems: _parseItems(json['confirmedItems']),
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0,
      currencyLabel: json['currencyLabel'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

class RequestCancellationResponseModel {
  final bool success;
  final String code;
  final String message;
  final RequestStatus status;
  final String statusLabel;

  RequestCancellationResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.status,
    required this.statusLabel,
  });

  factory RequestCancellationResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? const {};
    return RequestCancellationResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      status: data.containsKey('status')
          ? RequestStatus.fromApi(data['status'])
          : RequestStatus.cancelled,
      statusLabel: data['statusLabel'] as String? ?? '',
    );
  }
}
