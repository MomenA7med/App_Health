import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/confirm_request_target_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_my_requests_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_details_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_reply_use_case.dart';
import 'package:app_health/features/my_requests/presentation/bloc/my_requests_bloc.dart';
import 'package:app_health/features/my_requests/presentation/bloc/request_details_bloc.dart';
import 'package:app_health/features/my_requests/presentation/bloc/request_reply_bloc.dart';
import 'package:app_health/features/my_requests/presentation/screens/my_requests_screen.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_confirmed_screen.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_details_screen.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_reply_screen.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const String requestId = '093c5a7f-d8e4-4630-45c1-b79283b465ff';
const String targetA = '3c6f8da2-a1b7-4963-78f4-eac5b6e79822';
const String targetB = '4d7a9eb3-b2c8-4a74-8905-fbd6c7f8a944';

Map<String, dynamic> inboxJson(
  String id, {
  String status = 'HasReplies',
  int unread = 0,
}) => {
  'id': id,
  'orderNumber': 'RX-$id',
  'requestType': 'Prescription',
  'requestTypeLabel': 'Medicine request',
  'targetsCount': 3,
  'targetsLabel': 'Sent to 3 pharmacies',
  'status': status,
  'statusLabel': status == 'HasReplies' ? 'Two new replies' : 'Awaiting reply',
  'repliesCount': 2,
  'unreadRepliesCount': unread,
  'hasAttachments': true,
  'createdAtUtc': '2026-11-26T09:15:00Z',
};

MyRequestsResponseModel inboxResponse(
  List<Map<String, dynamic>> items, {
  int totalCount = 0,
  int page = 1,
}) => MyRequestsResponseModel.fromJson({
  'success': true,
  'data': {
    'items': items,
    'page': page,
    'pageSize': 10,
    'totalCount': totalCount == 0 ? items.length : totalCount,
  },
});

Map<String, dynamic> targetJson(
  String id, {
  String replyStatus = 'AvailableFull',
  bool hasReply = true,
}) => {
  'targetId': id,
  'entityId': 'entity-$id',
  'name': 'Pharmacy $id'.substring(0, 12),
  'branchName': 'Branch',
  'replyStatus': hasReply ? replyStatus : 'Pending',
  'replySummaryLabel': '3 items available',
  'availableItemsCount': 3,
  'totalRequestedItemsCount': 3,
  'totalPrice': 280,
  'currencyLabel': 'EGP',
  'hasReply': hasReply,
  'isUnread': hasReply,
  'isConfirmed': false,
  'canConfirm': hasReply,
};

RequestDetailsResponseModel detailsResponse({
  bool canCancel = true,
  String status = 'HasReplies',
}) => RequestDetailsResponseModel.fromJson({
  'success': true,
  'data': {
    'id': requestId,
    'orderNumber': 'RX-20481',
    'requestType': 'Prescription',
    'status': status,
    'statusLabel': 'Two replies',
    'orderDetails': 'Panadol Extra x2',
    'attachments': <Map<String, dynamic>>[],
    'attachmentsLabel': null,
    'scopeLocation': 'Nasr City, Cairo',
    'targetsLabel': 'Sent to 2 pharmacies',
    'repliesCount': 1,
    'targets': [targetJson(targetA), targetJson(targetB, hasReply: false)],
    'confirmedTargetId': null,
    'canCancel': canCancel,
  },
});

Map<String, dynamic> replyJson({bool canConfirm = true}) => {
  'requestId': requestId,
  'targetId': targetA,
  'orderNumber': 'RX-20481',
  'requestType': 'Prescription',
  'requestStatus': 'HasReplies',
  'name': 'Al Ezaby',
  'branchName': 'Nasr City',
  'replyStatus': 'AvailablePartial',
  'availabilityBadge': 'Partially available',
  'availabilityDetail': '2 of 3 requested items are available',
  'availableItemsCount': 2,
  'totalRequestedItemsCount': 3,
  'items': [
    {
      'id': 'i1',
      'name': 'Panadol Advance',
      'unitOrQuantityLabel': 'One pack',
      'quantity': 1,
      'unitPrice': 80,
      'lineTotal': 80,
    },
    {
      'id': 'i2',
      'name': 'Brufen 400',
      'unitOrQuantityLabel': 'One pack',
      'quantity': 1,
      'unitPrice': 100,
      'lineTotal': 100,
    },
  ],
  'totalAmount': 180,
  'currencyLabel': 'EGP',
  'isConfirmed': false,
  'canConfirm': canConfirm,
};

RequestConfirmationResponseModel confirmationResponse() =>
    RequestConfirmationResponseModel.fromJson({
      'success': true,
      'data': {
        'requestId': requestId,
        'targetId': targetA,
        'orderNumber': 'RX-20481',
        'requestType': 'Prescription',
        'status': 'Confirmed',
        'statusLabel': 'Confirmed',
        'entityName': 'Al Ezaby',
        'branchName': 'Nasr City',
        'confirmedItems': (replyJson()['items'] as List),
        'totalAmount': 180,
        'currencyLabel': 'EGP',
        'message': 'Order confirmed!',
      },
    });

ErrorApiModel apiError(String message) =>
    ErrorApiModel(isMessageLocalizationKey: false, message: message, code: 400);

class FakeRepository implements BaseMyRequestsRepository {
  Future<MyRequestsResponseModel> Function(MyRequestsSendModel) onList =
      (_) async => inboxResponse([]);
  Future<RequestDetailsResponseModel> Function() onDetails = () async =>
      detailsResponse();
  Future<RequestReplyResponseModel> Function() onReply = () async =>
      RequestReplyResponseModel.fromJson({
        'success': true,
        'data': replyJson(),
      });
  Future<RequestConfirmationResponseModel> Function() onConfirm = () async =>
      confirmationResponse();
  Future<RequestCancellationResponseModel> Function() onCancel = () async =>
      RequestCancellationResponseModel.fromJson({
        'success': true,
        'data': {'status': 'Cancelled', 'statusLabel': 'Cancelled'},
      });

  final List<MyRequestsSendModel> listCalls = [];
  int confirmCalls = 0;
  int cancelCalls = 0;
  int detailsCalls = 0;

  @override
  Future<MyRequestsResponseModel> getMyRequests(MyRequestsSendModel model) {
    listCalls.add(model);
    return onList(model);
  }

  @override
  Future<RequestDetailsResponseModel> getRequestDetails(String requestId) {
    detailsCalls++;
    return onDetails();
  }

  @override
  Future<RequestReplyResponseModel> getRequestReply(
    String requestId,
    String targetId,
  ) => onReply();

  @override
  Future<RequestConfirmationResponseModel> confirmRequestTarget(
    String requestId,
    String targetId,
  ) {
    confirmCalls++;
    return onConfirm();
  }

  @override
  Future<RequestCancellationResponseModel> cancelRequest(String requestId) {
    cancelCalls++;
    return onCancel();
  }
}

class _Localizations extends AppLocalizations {
  _Localizations(super.locale);

  final Map<String, dynamic> _strings =
      jsonDecode(File('locale/en.json').readAsStringSync())
          as Map<String, dynamic>;

  @override
  String? translate(String key) => _strings[key] as String? ?? key;
}

class _Delegate extends LocalizationsDelegate<AppLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) =>
      Future.value(_Localizations(locale));

  @override
  bool shouldReload(_Delegate old) => false;
}

Future<void> pumpRouter(
  WidgetTester tester,
  FakeRepository repository, {
  required Widget home,
}) async {
  tester.view.physicalSize = const Size(375, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: RequestConfirmedScreen.routeName,
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return RequestConfirmedScreen(
            confirmation: extra['confirmation'] as RequestConfirmationModel,
            deliveryAddress: extra['deliveryAddress'] as String?,
          );
        },
      ),
    ],
  );
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: const [
          _Delegate(),
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('models', () {
    test('enums parse names, numbers and unknown values', () {
      expect(RequestStatus.fromApi('HasReplies'), RequestStatus.hasReplies);
      expect(RequestStatus.fromApi(2), RequestStatus.confirmed);
      expect(RequestStatus.fromApi('3'), RequestStatus.cancelled);
      expect(RequestStatus.fromApi(null), RequestStatus.pendingReplies);
      expect(RequestType.fromApi('RadiologyScan'), RequestType.radiologyScan);
      expect(RequestType.fromApi(1), RequestType.labTest);
      expect(
        TargetReplyStatus.fromApi('AvailablePartial'),
        TargetReplyStatus.availablePartial,
      );
      expect(TargetReplyStatus.fromApi(3), TargetReplyStatus.unavailable);
      expect(TargetReplyStatus.fromApi(99), TargetReplyStatus.pending);
    });

    test('inbox response keeps items and paging', () {
      final model = inboxResponse([
        inboxJson('1', unread: 2),
        inboxJson('2', status: 'PendingReplies'),
      ], totalCount: 25);

      expect(model.items, hasLength(2));
      expect(model.items.first.unreadRepliesCount, 2);
      expect(model.items.last.status, RequestStatus.pendingReplies);
      expect(model.items.first.createdAt, isNotNull);
      expect(model.metaApiModel.totalPages, 3);
    });

    test('send model drops an empty search', () {
      expect(const MyRequestsSendModel(search: '  ').toMap(), {
        'page': 1,
        'pageSize': 10,
      });
      expect(const MyRequestsSendModel(search: ' RX-1 ', page: 2).toMap(), {
        'search': 'RX-1',
        'page': 2,
        'pageSize': 10,
      });
    });

    test('details parse targets and attachments', () {
      final details = detailsResponse().data;

      expect(details.targets, hasLength(2));
      expect(details.targets.first.hasReply, isTrue);
      expect(details.targets.last.replyStatus, TargetReplyStatus.pending);
      expect(details.attachments, isEmpty);
      expect(details.canCancel, isTrue);

      final cancelled = details.copyWith(
        status: RequestStatus.cancelled,
        canCancel: false,
      );
      expect(cancelled.status, RequestStatus.cancelled);
      expect(cancelled.canCancel, isFalse);
      expect(cancelled.targets, details.targets);
    });

    test('attachments parse url, type and image flag', () {
      final details = RequestDetailsModel.fromJson({
        'id': requestId,
        'attachments': [
          {
            'url': '/files/a.webp',
            'contentType': 'image/webp',
            'isImage': true,
          },
          {
            'url': '/files/b.pdf',
            'contentType': 'application/pdf',
            'isImage': false,
          },
        ],
      });

      expect(details.attachments, hasLength(2));
      expect(details.attachments.first.isImage, isTrue);
      expect(details.attachments.last.contentType, 'application/pdf');
      expect(details.attachments.last.isImage, isFalse);
    });

    test('reply and confirmation parse prices', () {
      final reply = RequestReplyResponseModel.fromJson({
        'data': replyJson(),
      }).data;
      expect(reply.items, hasLength(2));
      expect(reply.totalAmount, 180);
      expect(reply.replyStatus, TargetReplyStatus.availablePartial);
      expect(reply.canConfirm, isTrue);

      final confirmation = confirmationResponse().data;
      expect(confirmation.status, RequestStatus.confirmed);
      expect(confirmation.confirmedItems.last.lineTotal, 100);
    });

    test('missing data does not throw', () {
      expect(MyRequestsResponseModel.fromJson({}).items, isEmpty);
      expect(RequestDetailsResponseModel.fromJson({}).data.targets, isEmpty);
      expect(RequestReplyResponseModel.fromJson({}).data.items, isEmpty);
    });
  });

  group('blocs', () {
    test('list: loading then loaded, paging state for page 2', () async {
      final repo = FakeRepository()
        ..onList = (_) async => inboxResponse([inboxJson('1')]);
      final bloc = MyRequestsBloc(
        getMyRequestsUseCase: GetMyRequestsUseCase(repo),
      );

      final first = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<MyRequestsLoadingState>(),
          isA<MyRequestsLoadedState>(),
        ]),
      );
      bloc.add(const GetMyRequestsEvent(MyRequestsSendModel()));
      await first;

      final second = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<MyRequestsPagingLoadingState>(),
          isA<MyRequestsLoadedState>(),
        ]),
      );
      bloc.add(const GetMyRequestsEvent(MyRequestsSendModel(page: 2)));
      await second;
      await bloc.close();
    });

    test('list: emits the API error message', () async {
      final repo = FakeRepository()
        ..onList = (_) async => throw apiError('Server down');
      final bloc = MyRequestsBloc(
        getMyRequestsUseCase: GetMyRequestsUseCase(repo),
      );

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<MyRequestsLoadingState>(),
          isA<MyRequestsErrorState>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Server down',
          ),
        ]),
      );
      bloc.add(const GetMyRequestsEvent(MyRequestsSendModel()));
      await expectation;
      await bloc.close();
    });

    RequestDetailsBloc detailsBloc(FakeRepository repo) => RequestDetailsBloc(
      getRequestDetailsUseCase: GetRequestDetailsUseCase(repo),
      cancelRequestUseCase: CancelRequestUseCase(repo),
    );

    test('details: loads then cancels', () async {
      final repo = FakeRepository();
      final bloc = detailsBloc(repo);

      final loaded = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RequestDetailsLoadingState>(),
          isA<RequestDetailsLoadedState>(),
          isA<RequestCancellingState>(),
          isA<RequestCancelledState>().having(
            (s) => s.response.status,
            'status',
            RequestStatus.cancelled,
          ),
        ]),
      );
      bloc.add(const GetRequestDetailsEvent(requestId));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const CancelRequestEvent(requestId));
      await loaded;
      expect(repo.cancelCalls, 1);
      await bloc.close();
    });

    test('details: cancel failure is reported', () async {
      final repo = FakeRepository()
        ..onCancel = () async => throw apiError('Cannot cancel');
      final bloc = detailsBloc(repo);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RequestCancellingState>(),
          isA<RequestCancelErrorState>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Cannot cancel',
          ),
        ]),
      );
      bloc.add(const CancelRequestEvent(requestId));
      await expectation;
      await bloc.close();
    });

    RequestReplyBloc replyBloc(FakeRepository repo) => RequestReplyBloc(
      getRequestReplyUseCase: GetRequestReplyUseCase(repo),
      confirmRequestTargetUseCase: ConfirmRequestTargetUseCase(repo),
    );
    const params = RequestTargetParams(requestId: requestId, targetId: targetA);

    test('reply: loads then confirms', () async {
      final repo = FakeRepository();
      final bloc = replyBloc(repo);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RequestReplyLoadingState>(),
          isA<RequestReplyLoadedState>(),
          isA<RequestConfirmingState>(),
          isA<RequestConfirmedState>().having(
            (s) => s.confirmation.totalAmount,
            'totalAmount',
            180,
          ),
        ]),
      );
      bloc.add(const GetRequestReplyEvent(params));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ConfirmRequestReplyEvent(params));
      await expectation;
      expect(repo.confirmCalls, 1);
      await bloc.close();
    });

    test('reply: confirm failure is reported', () async {
      final repo = FakeRepository()
        ..onConfirm = () async => throw apiError('Already confirmed');
      final bloc = replyBloc(repo);

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<RequestConfirmingState>(),
          isA<RequestConfirmErrorState>().having(
            (s) => s.errorMessage,
            'errorMessage',
            'Already confirmed',
          ),
        ]),
      );
      bloc.add(const ConfirmRequestReplyEvent(params));
      await expectation;
      await bloc.close();
    });
  });

  group('my requests screen', () {
    testWidgets('lists requests and filters unread ones', (tester) async {
      final repo = FakeRepository()
        ..onList = (_) async => inboxResponse([
          inboxJson('1', unread: 2),
          inboxJson('2', status: 'PendingReplies'),
        ]);
      await pumpRouter(tester, repo, home: MyRequestsScreen(repository: repo));

      expect(find.text('My requests'), findsOneWidget);
      expect(find.text('RX-1'), findsOneWidget);
      expect(find.text('RX-2'), findsOneWidget);
      expect(find.text('Two new replies'), findsOneWidget);
      expect(find.text('Awaiting reply'), findsOneWidget);
      expect(repo.listCalls.single.page, 1);

      await tester.tap(find.text('Unread'));
      await tester.pumpAndSettle();
      expect(find.text('RX-1'), findsOneWidget);
      expect(find.text('RX-2'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.text('RX-2'), findsOneWidget);
    });

    testWidgets('searches by order number', (tester) async {
      final repo = FakeRepository()
        ..onList = (_) async => inboxResponse([inboxJson('1')]);
      await pumpRouter(tester, repo, home: MyRequestsScreen(repository: repo));

      await tester.enterText(find.byType(TextField), 'RX-1');
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(repo.listCalls.last.search, 'RX-1');
      expect(repo.listCalls.last.page, 1);
    });

    testWidgets('shows the empty state', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(tester, repo, home: MyRequestsScreen(repository: repo));

      expect(find.text('No requests yet'), findsOneWidget);
    });

    testWidgets('shows the error and retries', (tester) async {
      final repo = FakeRepository()
        ..onList = (_) async => throw apiError('Server down');
      await pumpRouter(tester, repo, home: MyRequestsScreen(repository: repo));

      expect(find.text('Server down'), findsWidgets);
      repo.onList = (_) async => inboxResponse([inboxJson('1')]);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('RX-1'), findsOneWidget);
    });
  });

  group('request details screen', () {
    testWidgets('shows targets, scope and the cancel button', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestDetailsScreen(requestId: requestId, repository: repo),
      );

      expect(find.text('Request details'), findsOneWidget);
      expect(find.text('Two replies'), findsOneWidget);
      expect(find.text('RX-20481'), findsOneWidget);
      expect(find.text('Nasr City, Cairo'), findsOneWidget);
      expect(find.text('Sent to 2 pharmacies'), findsOneWidget);
      expect(find.text('3 items available'), findsOneWidget);
      expect(find.text('Awaiting reply'), findsOneWidget);
      expect(find.text('Cancel request'), findsOneWidget);
    });

    testWidgets('hides cancel when the request cannot be cancelled', (
      tester,
    ) async {
      final repo = FakeRepository()
        ..onDetails = () async => detailsResponse(canCancel: false);
      await pumpRouter(
        tester,
        repo,
        home: RequestDetailsScreen(requestId: requestId, repository: repo),
      );

      expect(find.text('Cancel request'), findsNothing);
    });

    testWidgets('cancel asks for confirmation before calling the API', (
      tester,
    ) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestDetailsScreen(requestId: requestId, repository: repo),
      );

      await tester.tap(find.text('Cancel request'));
      await tester.pumpAndSettle();
      expect(find.text('Cancel request?'), findsOneWidget);

      // Keeping the request does nothing.
      await tester.tap(find.text('Keep request'));
      await tester.pumpAndSettle();
      expect(repo.cancelCalls, 0);

      await tester.tap(find.text('Cancel request'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm cancellation'));
      await tester.pumpAndSettle();

      expect(repo.cancelCalls, 1);
      // Details reloaded after the cancellation.
      expect(repo.detailsCalls, 2);
    });

    testWidgets('shows the error with retry', (tester) async {
      final repo = FakeRepository()
        ..onDetails = () async => throw apiError('Not found');
      await pumpRouter(
        tester,
        repo,
        home: RequestDetailsScreen(requestId: requestId, repository: repo),
      );

      expect(find.text('Not found'), findsWidgets);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('request reply screen', () {
    testWidgets('shows items, prices and the total', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      expect(find.text('Pharmacy reply'), findsOneWidget);
      expect(find.text('Al Ezaby'), findsOneWidget);
      expect(find.text('Request RX-20481'), findsOneWidget);
      expect(find.text('Partially available'), findsOneWidget);
      expect(find.text('2 of 3 requested items are available'), findsOneWidget);
      expect(find.text('Panadol Advance'), findsOneWidget);
      expect(find.text('80 EGP'), findsOneWidget);
      expect(find.text('180 EGP'), findsOneWidget);
      expect(find.text('Confirm order'), findsOneWidget);
    });

    testWidgets('delivery checkbox reveals the address field', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      expect(find.text('Deliver the order to my home'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.text('Deliver the order to my home'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);

      await tester.tap(find.text('Deliver the order to my home'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('delivery needs an address before confirming', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      await tester.tap(find.text('Deliver the order to my home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();

      expect(find.text('Enter the delivery address'), findsOneWidget);
      expect(repo.confirmCalls, 0);
    });

    testWidgets('confirming opens the summary with the delivery address', (
      tester,
    ) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      await tester.tap(find.text('Deliver the order to my home'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '12 Tahrir St, Cairo');
      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();

      expect(repo.confirmCalls, 1);
      expect(find.text('Order confirmed!'), findsOneWidget);
      expect(find.text('Delivery address'), findsOneWidget);
      expect(find.text('12 Tahrir St, Cairo'), findsOneWidget);
      expect(find.text('Back to my requests'), findsOneWidget);
    });

    testWidgets('confirming without delivery shows no address', (tester) async {
      final repo = FakeRepository();
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      await tester.tap(find.text('Confirm order'));
      await tester.pumpAndSettle();

      expect(repo.confirmCalls, 1);
      expect(find.text('Order confirmed!'), findsOneWidget);
      expect(find.text('Delivery address'), findsNothing);
    });

    testWidgets('a reply that cannot be confirmed has no confirm button', (
      tester,
    ) async {
      final repo = FakeRepository()
        ..onReply = () async => RequestReplyResponseModel.fromJson({
          'data': replyJson(canConfirm: false),
        });
      await pumpRouter(
        tester,
        repo,
        home: RequestReplyScreen(
          requestId: requestId,
          targetId: targetA,
          repository: repo,
        ),
      );

      expect(find.text('Confirm order'), findsNothing);
      expect(find.text('Deliver the order to my home'), findsNothing);
    });
  });
}
