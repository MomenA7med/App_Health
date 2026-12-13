import 'package:app_health/features/my_requests/data/models/request_enums.dart';

class RequestDetailsResponseModel {
  final bool success;
  final String code;
  final String message;
  final RequestDetailsModel data;

  RequestDetailsResponseModel({
    required this.success,
    required this.code,
    required this.message,
    required this.data,
  });

  factory RequestDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    return RequestDetailsResponseModel(
      success: json['success'] as bool? ?? false,
      code: json['code'] as String? ?? '',
      message: json['message'] as String? ?? '',
      data: RequestDetailsModel.fromJson(
        json['data'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class RequestDetailsModel {
  final String id;
  final String orderNumber;
  final RequestType requestType;
  final String requestTypeLabel;
  final RequestStatus status;
  final String statusLabel;
  final String? orderDetails;
  final List<RequestAttachmentModel> attachments;
  final String? attachmentsLabel;
  final String scopeLocation;
  final String targetsLabel;
  final int repliesCount;
  final List<RequestTargetModel> targets;
  final String? confirmedTargetId;
  final bool canCancel;

  RequestDetailsModel({
    required this.id,
    this.orderNumber = '',
    this.requestType = RequestType.prescription,
    this.requestTypeLabel = '',
    this.status = RequestStatus.pendingReplies,
    this.statusLabel = '',
    this.orderDetails,
    this.attachments = const [],
    this.attachmentsLabel,
    this.scopeLocation = '',
    this.targetsLabel = '',
    this.repliesCount = 0,
    this.targets = const [],
    this.confirmedTargetId,
    this.canCancel = false,
  });

  factory RequestDetailsModel.fromJson(Map<String, dynamic> json) {
    return RequestDetailsModel(
      id: json['id'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      requestType: RequestType.fromApi(json['requestType']),
      requestTypeLabel: json['requestTypeLabel'] as String? ?? '',
      status: RequestStatus.fromApi(json['status']),
      statusLabel: json['statusLabel'] as String? ?? '',
      orderDetails: json['orderDetails'] as String?,
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map(
                (item) => RequestAttachmentModel.fromJson(
                  item as Map<String, dynamic>,
                ),
              )
              .toList() ??
          [],
      attachmentsLabel: json['attachmentsLabel'] as String?,
      scopeLocation: json['scopeLocation'] as String? ?? '',
      targetsLabel: json['targetsLabel'] as String? ?? '',
      repliesCount: (json['repliesCount'] as num?)?.toInt() ?? 0,
      targets:
          (json['targets'] as List<dynamic>?)
              ?.map(
                (item) =>
                    RequestTargetModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
      confirmedTargetId: json['confirmedTargetId'] as String?,
      canCancel: json['canCancel'] as bool? ?? false,
    );
  }

  RequestDetailsModel copyWith({
    RequestStatus? status,
    String? statusLabel,
    bool? canCancel,
  }) {
    return RequestDetailsModel(
      id: id,
      orderNumber: orderNumber,
      requestType: requestType,
      requestTypeLabel: requestTypeLabel,
      status: status ?? this.status,
      statusLabel: statusLabel ?? this.statusLabel,
      orderDetails: orderDetails,
      attachments: attachments,
      attachmentsLabel: attachmentsLabel,
      scopeLocation: scopeLocation,
      targetsLabel: targetsLabel,
      repliesCount: repliesCount,
      targets: targets,
      confirmedTargetId: confirmedTargetId,
      canCancel: canCancel ?? this.canCancel,
    );
  }
}

class RequestAttachmentModel {
  final String url;
  final String contentType;
  final bool isImage;

  RequestAttachmentModel({
    required this.url,
    this.contentType = '',
    this.isImage = true,
  });

  factory RequestAttachmentModel.fromJson(Map<String, dynamic> json) {
    return RequestAttachmentModel(
      url: json['url'] as String? ?? '',
      contentType: json['contentType'] as String? ?? '',
      isImage: json['isImage'] as bool? ?? true,
    );
  }
}

class RequestTargetModel {
  final String targetId;
  final String entityId;
  final String name;
  final String branchName;
  final String? logoUrl;
  final TargetReplyStatus replyStatus;
  final String replySummaryLabel;
  final int availableItemsCount;
  final int totalRequestedItemsCount;
  final double totalPrice;
  final String currencyLabel;
  final bool hasReply;
  final bool isUnread;
  final bool isConfirmed;
  final bool canConfirm;

  RequestTargetModel({
    required this.targetId,
    this.entityId = '',
    this.name = '',
    this.branchName = '',
    this.logoUrl,
    this.replyStatus = TargetReplyStatus.pending,
    this.replySummaryLabel = '',
    this.availableItemsCount = 0,
    this.totalRequestedItemsCount = 0,
    this.totalPrice = 0,
    this.currencyLabel = '',
    this.hasReply = false,
    this.isUnread = false,
    this.isConfirmed = false,
    this.canConfirm = false,
  });

  factory RequestTargetModel.fromJson(Map<String, dynamic> json) {
    return RequestTargetModel(
      targetId: json['targetId'] as String? ?? '',
      entityId: json['entityId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      branchName: json['branchName'] as String? ?? '',
      logoUrl: json['logoUrl'] as String?,
      replyStatus: TargetReplyStatus.fromApi(json['replyStatus']),
      replySummaryLabel: json['replySummaryLabel'] as String? ?? '',
      availableItemsCount: (json['availableItemsCount'] as num?)?.toInt() ?? 0,
      totalRequestedItemsCount:
          (json['totalRequestedItemsCount'] as num?)?.toInt() ?? 0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0,
      currencyLabel: json['currencyLabel'] as String? ?? '',
      hasReply: json['hasReply'] as bool? ?? false,
      isUnread: json['isUnread'] as bool? ?? false,
      isConfirmed: json['isConfirmed'] as bool? ?? false,
      canConfirm: json['canConfirm'] as bool? ?? false,
    );
  }
}
