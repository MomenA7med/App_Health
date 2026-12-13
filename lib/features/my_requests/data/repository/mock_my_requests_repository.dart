// TEMPORARY MOCK: in-memory data so the whole flow can be previewed without
// the backend. Turn it off with `kUseMockMyRequests` in
// my_requests_repository_factory.dart (or delete this file).
import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/core/data/models/meta/meta_api_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';

class _MockItem {
  final String name;
  final String unit;
  final int quantity;
  final double price;

  const _MockItem(this.name, this.unit, this.quantity, this.price);
}

class _MockTarget {
  final String id;
  final String name;
  final String branch;
  final TargetReplyStatus status;
  final List<_MockItem> items;
  bool isUnread;

  _MockTarget(this.id, this.name, this.branch, this.status, this.items)
    : isUnread = status != TargetReplyStatus.pending;

  bool get hasReply => status != TargetReplyStatus.pending;
  double get total => items.fold(0, (sum, i) => sum + i.price * i.quantity);
}

class _MockRequest {
  final String id;
  final String orderNumber;
  final RequestType type;
  final String typeLabel;
  final String targetsLabel;
  final DateTime createdAt;
  final String? orderDetails;
  final List<_MockTarget> targets;
  RequestStatus status;
  String? confirmedTargetId;

  _MockRequest({
    required this.id,
    required this.orderNumber,
    required this.type,
    required this.typeLabel,
    required this.targetsLabel,
    required this.createdAt,
    required this.targets,
    required this.status,
    this.orderDetails,
  });

  int get repliesCount => targets.where((t) => t.hasReply).length;
  int get unreadCount => targets.where((t) => t.isUnread).length;

  String get statusLabel {
    switch (status) {
      case RequestStatus.pendingReplies:
        return 'بانتظار الردود';
      case RequestStatus.hasReplies:
        return repliesCount == 1 ? 'ردّ واحد' : 'ردّان جديدان';
      case RequestStatus.confirmed:
        return 'مؤكد';
      case RequestStatus.cancelled:
        return 'ملغي';
    }
  }
}

class MockMyRequestsRepository implements BaseMyRequestsRepository {
  MockMyRequestsRepository() {
    final now = DateTime.now();
    _requests = [
      _MockRequest(
        id: 'mock-request-1',
        orderNumber: 'RX-20481',
        type: RequestType.prescription,
        typeLabel: 'طلب أدوية',
        targetsLabel: 'أُرسل إلى ٣ صيدليات',
        createdAt: now.subtract(const Duration(hours: 3)),
        orderDetails: 'بانادول أدفانس، بروفين ٤٠٠ مجم، فيتامين C',
        status: RequestStatus.hasReplies,
        targets: [
          _MockTarget(
            'mock-target-1',
            'صيدليات العزبي',
            'فرع مدينة نصر',
            TargetReplyStatus.availableFull,
            const [
              _MockItem('بانادول أدفانس', 'عبوة واحدة', 1, 80),
              _MockItem('بروفين ٤٠٠ مجم', 'عبوة واحدة', 1, 100),
              _MockItem('فيتامين C', 'عبوة واحدة', 1, 100),
            ],
          ),
          _MockTarget(
            'mock-target-2',
            'صيدليات سيف',
            'فرع المعادي',
            TargetReplyStatus.availablePartial,
            const [
              _MockItem('بانادول أدفانس', 'عبوة واحدة', 1, 80),
              _MockItem('بروفين ٤٠٠ مجم', 'عبوة واحدة', 1, 100),
            ],
          ),
          _MockTarget(
            'mock-target-3',
            'صيدليات رشدي',
            'فرع الزمالك',
            TargetReplyStatus.pending,
            const [],
          ),
        ],
      ),
      _MockRequest(
        id: 'mock-request-2',
        orderNumber: 'LB-20476',
        type: RequestType.labTest,
        typeLabel: 'طلب تحاليل',
        targetsLabel: 'أُرسل إلى معمل واحد',
        createdAt: now.subtract(const Duration(hours: 5)),
        orderDetails: 'صورة دم كاملة، سكر صائم',
        status: RequestStatus.hasReplies,
        targets: [
          _MockTarget(
            'mock-target-4',
            'معمل البرج',
            'فرع مصر الجديدة',
            TargetReplyStatus.availableFull,
            const [
              _MockItem('صورة دم كاملة', 'تحليل واحد', 1, 150),
              _MockItem('سكر صائم', 'تحليل واحد', 1, 60),
            ],
          ),
        ],
      ),
      _MockRequest(
        id: 'mock-request-3',
        orderNumber: 'RX-20463',
        type: RequestType.prescription,
        typeLabel: 'طلب أدوية',
        targetsLabel: 'أُرسل إلى صيدلية واحدة',
        createdAt: now.subtract(const Duration(days: 1)),
        orderDetails: 'مضاد حيوي حسب الروشتة',
        status: RequestStatus.pendingReplies,
        targets: [
          _MockTarget(
            'mock-target-5',
            'صيدليات رشدي',
            'فرع الزمالك',
            TargetReplyStatus.pending,
            const [],
          ),
        ],
      ),
    ];
  }

  late final List<_MockRequest> _requests;

  static const Duration _latency = Duration(milliseconds: 400);

  _MockRequest _find(String id) => _requests.firstWhere(
    (r) => r.id == id,
    orElse: () => throw ErrorApiModel(
      isMessageLocalizationKey: false,
      message: 'الطلب غير موجود',
      code: 404,
    ),
  );

  RequestTargetModel _targetModel(_MockRequest r, _MockTarget t) {
    final bool confirmable =
        t.hasReply &&
        r.confirmedTargetId == null &&
        r.status != RequestStatus.cancelled;
    return RequestTargetModel(
      targetId: t.id,
      entityId: 'mock-entity-${t.id}',
      name: t.name,
      branchName: t.branch,
      replyStatus: t.status,
      replySummaryLabel: _summary(t),
      availableItemsCount: t.items.length,
      totalRequestedItemsCount: 3,
      totalPrice: t.total,
      currencyLabel: 'ج.م',
      hasReply: t.hasReply,
      isUnread: t.isUnread,
      isConfirmed: r.confirmedTargetId == t.id,
      canConfirm: confirmable,
    );
  }

  String _summary(_MockTarget t) {
    switch (t.status) {
      case TargetReplyStatus.pending:
        return 'بانتظار الرد';
      case TargetReplyStatus.availableFull:
        return '${t.items.length} أصناف متاحة';
      case TargetReplyStatus.availablePartial:
        return 'صنفان متاحان';
      case TargetReplyStatus.unavailable:
        return 'غير متوفر';
    }
  }

  @override
  Future<MyRequestsResponseModel> getMyRequests(
    MyRequestsSendModel sendModel,
  ) async {
    await Future<void>.delayed(_latency);
    final String query = (sendModel.search ?? '').trim().toLowerCase();
    final matches = _requests
        .where(
          (r) => query.isEmpty || r.orderNumber.toLowerCase().contains(query),
        )
        .toList();
    final int start = (sendModel.page - 1) * sendModel.pageSize;
    final page = start >= matches.length
        ? <_MockRequest>[]
        : matches.skip(start).take(sendModel.pageSize).toList();

    return MyRequestsResponseModel(
      success: true,
      code: 'REQUESTS_RETRIEVED',
      message: '',
      items: [
        for (final r in page)
          RequestInboxItemModel(
            id: r.id,
            orderNumber: r.orderNumber,
            requestType: r.type,
            requestTypeLabel: r.typeLabel,
            targetsCount: r.targets.length,
            targetsLabel: r.targetsLabel,
            status: r.status,
            statusLabel: r.statusLabel,
            repliesCount: r.repliesCount,
            unreadRepliesCount: r.unreadCount,
            createdAt: r.createdAt,
          ),
      ],
      metaApiModel: MetaApiModel(
        currentPage: sendModel.page,
        totalPages: (matches.length / sendModel.pageSize).ceil(),
        total: matches.length,
      ),
    );
  }

  @override
  Future<RequestDetailsResponseModel> getRequestDetails(
    String requestId,
  ) async {
    await Future<void>.delayed(_latency);
    final r = _find(requestId);
    return RequestDetailsResponseModel(
      success: true,
      code: 'REQUEST_RETRIEVED',
      message: '',
      data: RequestDetailsModel(
        id: r.id,
        orderNumber: r.orderNumber,
        requestType: r.type,
        requestTypeLabel: r.typeLabel,
        status: r.status,
        statusLabel: r.statusLabel,
        orderDetails: r.orderDetails,
        scopeLocation: 'مدينة نصر، القاهرة',
        targetsLabel: r.targetsLabel.replaceFirst('أُرسل إلى', 'أُرسل إلى'),
        repliesCount: r.repliesCount,
        targets: [for (final t in r.targets) _targetModel(r, t)],
        confirmedTargetId: r.confirmedTargetId,
        canCancel:
            r.confirmedTargetId == null && r.status != RequestStatus.cancelled,
      ),
    );
  }

  @override
  Future<RequestReplyResponseModel> getRequestReply(
    String requestId,
    String targetId,
  ) async {
    await Future<void>.delayed(_latency);
    final r = _find(requestId);
    final t = r.targets.firstWhere((t) => t.id == targetId);
    t.isUnread = false;
    final bool full = t.status == TargetReplyStatus.availableFull;
    final target = _targetModel(r, t);
    return RequestReplyResponseModel(
      success: true,
      code: 'REQUEST_REPLY_RETRIEVED',
      message: '',
      data: RequestReplyModel(
        requestId: r.id,
        targetId: t.id,
        orderNumber: r.orderNumber,
        requestType: r.type,
        requestStatus: r.status,
        name: t.name,
        branchName: t.branch,
        replyStatus: t.status,
        availabilityBadge: full ? 'متوفر بالكامل' : 'متوفر جزئيًا',
        availabilityDetail: full ? null : 'متوفر صنفان من أصل ٣ أصناف مطلوبة.',
        availableItemsCount: t.items.length,
        totalRequestedItemsCount: 3,
        items: [
          for (int i = 0; i < t.items.length; i++)
            RequestReplyItemModel(
              id: '${t.id}-item-$i',
              name: t.items[i].name,
              unitOrQuantityLabel: t.items[i].unit,
              quantity: t.items[i].quantity,
              unitPrice: t.items[i].price,
              lineTotal: t.items[i].price * t.items[i].quantity,
            ),
        ],
        totalAmount: t.total,
        currencyLabel: 'ج.م',
        isConfirmed: target.isConfirmed,
        canConfirm: target.canConfirm,
      ),
    );
  }

  @override
  Future<RequestConfirmationResponseModel> confirmRequestTarget(
    String requestId,
    String targetId,
  ) async {
    await Future<void>.delayed(_latency);
    final r = _find(requestId);
    final t = r.targets.firstWhere((t) => t.id == targetId);
    r.status = RequestStatus.confirmed;
    r.confirmedTargetId = t.id;
    return RequestConfirmationResponseModel(
      success: true,
      code: 'REQUEST_CONFIRMED',
      message: '',
      data: RequestConfirmationModel(
        requestId: r.id,
        targetId: t.id,
        orderNumber: r.orderNumber,
        requestType: r.type,
        status: RequestStatus.confirmed,
        statusLabel: 'مؤكد',
        entityName: t.name,
        branchName: t.branch,
        confirmedItems: [
          for (int i = 0; i < t.items.length; i++)
            RequestReplyItemModel(
              id: '${t.id}-item-$i',
              name: t.items[i].name,
              unitOrQuantityLabel: t.items[i].unit,
              quantity: t.items[i].quantity,
              unitPrice: t.items[i].price,
              lineTotal: t.items[i].price * t.items[i].quantity,
            ),
        ],
        totalAmount: t.total,
        currencyLabel: 'ج.م',
        message: 'تم تأكيد طلبك',
      ),
    );
  }

  @override
  Future<RequestCancellationResponseModel> cancelRequest(
    String requestId,
  ) async {
    await Future<void>.delayed(_latency);
    final r = _find(requestId);
    r.status = RequestStatus.cancelled;
    return RequestCancellationResponseModel(
      success: true,
      code: 'REQUEST_CANCELLED',
      message: '',
      status: RequestStatus.cancelled,
      statusLabel: 'ملغي',
    );
  }
}
