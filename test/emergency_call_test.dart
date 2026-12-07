import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';
import 'package:app_health/features/emergency_call/presentation/bloc/emergency_call_bloc.dart';
import 'package:app_health/features/emergency_call/presentation/screens/emergency_call_screen.dart';
import 'package:app_health/features/emergency_call/presentation/widgets/emergency_call_views.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const String callId = 'call-1';
const String doctorId = 'doctor-1';

CallDetailModel callWith(CallStatus status, {int duration = 0}) =>
    CallDetailModel.fromJson({
      'id': callId,
      'roomId': 'room-1',
      'patientId': 'patient-1',
      'doctorId': doctorId,
      'callType': 'Video',
      'status': status.apiValue,
      'durationInSeconds': duration,
    });

const CallTokenModel token = CallTokenModel(
  callId: callId,
  appId: 197679887,
  roomId: 'room-1',
  userId: 'u_abc',
  token: 'zego-token',
  tokenExpirationSeconds: 3600,
);

CallHubEventModel hubEvent(CallHubEventType type, {String id = callId}) =>
    CallHubEventModel(
      type: type,
      callId: id,
      roomId: 'room-1',
      status: CallStatus.unknown,
    );

ErrorApiModel apiError(String code, {String message = 'Server message'}) =>
    ErrorApiModel(
      isMessageLocalizationKey: false,
      message: message,
      code: 1004,
      apiErrorCode: code,
    );

class FakeCallRepository implements BaseEmergencyCallRepository {
  final List<String> requests = [];

  Future<CallDetailModel> Function() onCreate = () async =>
      callWith(CallStatus.pending);
  Future<CallDetailModel> Function() onGet = () async =>
      callWith(CallStatus.pending);
  Future<CallTokenModel> Function() onToken = () async => token;
  Future<CallDetailModel> Function() onCancel = () async =>
      callWith(CallStatus.cancelled);
  Future<CallDetailModel> Function() onEnd = () async =>
      callWith(CallStatus.completed, duration: 125);
  Future<void> Function() onReview = () async {};

  @override
  Future<CallDetailModel> createCall(CreateCallSendModel sendModel) {
    requests.add('create:${sendModel.doctorId}:${sendModel.callType}');
    return onCreate();
  }

  @override
  Future<CallDetailModel> getCall(String id) {
    requests.add('get');
    return onGet();
  }

  @override
  Future<CallTokenModel> getCallToken(String id) {
    requests.add('token');
    return onToken();
  }

  @override
  Future<CallDetailModel> joinCall(String id) async {
    requests.add('join');
    return callWith(CallStatus.active);
  }

  @override
  Future<CallDetailModel> leaveCall(String id) async {
    requests.add('leave');
    return callWith(CallStatus.active);
  }

  @override
  Future<CallDetailModel> endCall(String id) {
    requests.add('end');
    return onEnd();
  }

  @override
  Future<CallDetailModel> cancelCall(String id) {
    requests.add('cancel');
    return onCancel();
  }

  @override
  Future<void> submitDoctorReview(SubmitReviewSendModel sendModel) {
    requests.add('review:${sendModel.rating}:${sendModel.comment}');
    return onReview();
  }
}

class FakeHub implements BaseCallHubService {
  final StreamController<CallHubEventModel> _events =
      StreamController<CallHubEventModel>.broadcast();
  final StreamController<void> _reconnected =
      StreamController<void>.broadcast();
  bool failToConnect = false;
  bool disconnected = false;

  void send(CallHubEventModel event) => _events.add(event);

  @override
  Stream<CallHubEventModel> get events => _events.stream;

  @override
  Stream<void> get reconnected => _reconnected.stream;

  @override
  Future<void> connect() async {
    if (failToConnect) throw Exception('hub unavailable');
  }

  @override
  Future<void> disconnect() async => disconnected = true;
}

EmergencyCallBloc buildBloc(
  FakeCallRepository repository,
  FakeHub hub, {
  bool permissionsGranted = true,
  Duration missedCheckDelay = const Duration(minutes: 5),
  Duration pollInterval = const Duration(minutes: 5),
}) {
  return EmergencyCallBloc(
    doctorId: doctorId,
    repository: repository,
    hubService: hub,
    requestPermissions: () async => permissionsGranted,
    missedCheckDelay: missedCheckDelay,
    pollInterval: pollInterval,
  );
}

Future<T> waitFor<T extends EmergencyCallState>(
  EmergencyCallBloc bloc, [
  bool Function(T state)? where,
]) async {
  bool matches(EmergencyCallState state) =>
      state is T && (where?.call(state) ?? true);
  if (matches(bloc.state)) return bloc.state as T;
  final EmergencyCallState state = await bloc.stream
      .firstWhere(matches)
      .timeout(const Duration(seconds: 2));
  return state as T;
}

/// Lets queued bloc events and fake futures run.
Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

/// Starts a call and waits until it is ringing.
Future<EmergencyCallBloc> ringingBloc(
  FakeCallRepository repository,
  FakeHub hub,
) async {
  final EmergencyCallBloc bloc = buildBloc(repository, hub)
    ..add(const StartEmergencyCallEvent());
  await waitFor<EmergencyCallRingingState>(bloc);
  return bloc;
}

Future<EmergencyCallBloc> inCallBloc(
  FakeCallRepository repository,
  FakeHub hub,
) async {
  final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
  hub.send(hubEvent(CallHubEventType.callAccepted));
  await waitFor<EmergencyCallInCallState>(bloc);
  return bloc;
}

final EmergencyDoctorModel doctor = EmergencyDoctorModel.fromJson({
  'id': doctorId,
  'specialtyId': 'specialty-1',
  'name': 'Dr. Ahmed Ali',
  'title': 'Internal medicine consultant',
  'gender': 'Male',
  'ratingAverage': 4.8,
  'totalReviews': 20,
  'isAvailableNow': true,
  'isGeneralPractitioner': false,
  'isFavorite': false,
  'avatarUrl': null,
});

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

/// Opens the call screen on top of a placeholder list page.
Future<void> pumpCallScreen(
  WidgetTester tester,
  FakeCallRepository repository,
  FakeHub hub,
) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final GoRouter router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('doctors list')),
      ),
      GoRoute(
        path: '/call',
        builder: (_, _) => EmergencyCallScreen(
          doctor: doctor,
          repository: repository,
          hubService: hub,
          requestPermissions: () async => true,
          callViewBuilder: (_, _) => const Text('zego call view'),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);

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
  router.push('/call');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  group('models', () {
    test('parses call details from the API envelope', () {
      final CallDetailModel call = CallDetailModel.fromApiResponse({
        'success': true,
        'data': {
          'id': callId,
          'roomId': 'room-1',
          'doctorId': doctorId,
          'callType': 'Video',
          'status': 'Accepted',
          'durationInSeconds': '42',
          'doctor': {'id': doctorId, 'role': 'Doctor', 'name': 'Dr. Ahmed'},
        },
      });

      expect(call.status, CallStatus.accepted);
      expect(call.status.isJoinable, isTrue);
      expect(call.durationInSeconds, 42);
      expect(call.doctor!.name, 'Dr. Ahmed');
      expect(CallStatus.fromApi('Something new'), CallStatus.unknown);
      expect(CallStatus.fromApi('missed').isFinished, isTrue);
    });

    test('reads the token app id as a number or a string', () {
      Map<String, dynamic> json(Object appId) => {
        'data': {
          'callId': callId,
          'appId': appId,
          'roomId': 'room-1',
          'userId': 'u_abc',
          'token': 't',
          'tokenExpirationSeconds': 3600,
        },
      };

      expect(CallTokenModel.fromApiResponse(json(197679887)).appId, 197679887);
      expect(
        CallTokenModel.fromApiResponse(json('197679887')).appId,
        197679887,
      );
      expect(CallTokenModel.fromApiResponse(json(1)).userId, 'u_abc');
    });

    test('parses hub event payloads', () {
      final CallHubEventModel? event = CallHubEventModel.fromHubArguments(
        CallHubEventType.callAccepted,
        [
          {'callId': callId, 'roomId': 'room-1', 'status': 'Accepted'},
        ],
      );

      expect(event!.callId, callId);
      expect(event.status, CallStatus.accepted);
      expect(
        CallHubEventModel.fromHubArguments(CallHubEventType.callEnded, []),
        isNull,
      );
    });

    test('keeps the backend error code from a failed response', () {
      final RequestOptions options = RequestOptions(path: '/api/calls');
      final ErrorApiModel error = ErrorApiModel.identifyError(
        error: DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 409,
            data: {'code': 'CALL_ALREADY_ACTIVE', 'message': 'Busy'},
          ),
        ),
      );

      expect(error.apiErrorCode, 'CALL_ALREADY_ACTIVE');
      expect(error.message, 'Busy');
    });
  });

  group('EmergencyCallBloc', () {
    late FakeCallRepository repository;
    late FakeHub hub;

    setUp(() {
      repository = FakeCallRepository();
      hub = FakeHub();
    });

    test('rings, connects on accept, joins and ends the call', () async {
      final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
      expect(repository.requests.first, 'create:$doctorId:Video');

      hub.send(hubEvent(CallHubEventType.callAccepted));
      final EmergencyCallInCallState inCall =
          await waitFor<EmergencyCallInCallState>(bloc);
      expect(inCall.token, token);

      bloc.add(const EmergencyCallRoomJoinedEvent());
      bloc.add(const EmergencyCallRoomJoinedEvent());
      await settle();
      expect(repository.requests.where((r) => r == 'join'), hasLength(1));

      bloc.add(const EmergencyCallLocalHangUpEvent());
      final EmergencyCallEndedState ended =
          await waitFor<EmergencyCallEndedState>(bloc);
      expect(ended.call.durationInSeconds, 125);
      expect(repository.requests, contains('end'));

      await bloc.close();
      expect(repository.requests, isNot(contains('leave')));
      expect(hub.disconnected, isTrue);
    });

    test('stops when permissions are denied', () async {
      final EmergencyCallBloc bloc = buildBloc(
        repository,
        hub,
        permissionsGranted: false,
      )..add(const StartEmergencyCallEvent());

      await waitFor<EmergencyCallPermissionDeniedState>(bloc);
      expect(repository.requests, isEmpty);
      await bloc.close();
    });

    test('maps create errors to failures', () async {
      repository.onCreate = () async =>
          throw apiError(CallApiErrorCodes.callAlreadyActive);
      var bloc = buildBloc(repository, hub)
        ..add(const StartEmergencyCallEvent());
      var failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.alreadyActive);
      await bloc.close();

      repository.onCreate = () async =>
          throw apiError(CallApiErrorCodes.doctorNotEligible);
      bloc = buildBloc(repository, hub)..add(const StartEmergencyCallEvent());
      failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.doctorNotEligible);
      await bloc.close();

      repository.onCreate = () async => throw apiError('SOMETHING_ELSE');
      bloc = buildBloc(repository, hub)..add(const StartEmergencyCallEvent());
      failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.other);
      expect(failed.errorMessage, 'Server message');
      await bloc.close();
    });

    test('fails when the doctor rejects or misses the call', () async {
      var bloc = await ringingBloc(repository, hub);
      hub.send(hubEvent(CallHubEventType.callRejected));
      var failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.rejected);
      await bloc.close();

      bloc = await ringingBloc(repository, hub);
      hub.send(hubEvent(CallHubEventType.callMissed));
      failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.missed);
      await bloc.close();
    });

    test('ignores hub events for other calls', () async {
      final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
      hub.send(hubEvent(CallHubEventType.callRejected, id: 'other-call'));
      await settle();

      expect(bloc.state, isA<EmergencyCallRingingState>());
      await bloc.close();
    });

    test('cancels a ringing call', () async {
      final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
      bloc.add(const CancelEmergencyCallEvent());

      await waitFor<EmergencyCallClosedState>(bloc);
      await settle();
      expect(repository.requests, contains('cancel'));
      expect(repository.requests, isNot(contains('end')));

      await bloc.close();
      expect(repository.requests.where((r) => r == 'cancel'), hasLength(1));
    });

    test('ends the call if the doctor accepted while cancelling', () async {
      repository.onCancel = () async =>
          throw apiError(CallApiErrorCodes.callNotCancellable);
      final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
      bloc.add(const CancelEmergencyCallEvent());

      await waitFor<EmergencyCallClosedState>(bloc);
      await settle();
      expect(repository.requests, containsAllInOrder(['cancel', 'end']));
      await bloc.close();
    });

    test('cancels on the server when closed while ringing', () async {
      final EmergencyCallBloc bloc = await ringingBloc(repository, hub);
      await bloc.close();
      await settle();

      expect(repository.requests, contains('cancel'));
    });

    test('cancels a call created after the patient left', () async {
      final Completer<CallDetailModel> created = Completer();
      repository.onCreate = () => created.future;
      final EmergencyCallBloc bloc = buildBloc(repository, hub)
        ..add(const StartEmergencyCallEvent());
      await settle();

      bloc.add(const CancelEmergencyCallEvent());
      await waitFor<EmergencyCallClosedState>(bloc);
      created.complete(callWith(CallStatus.pending));
      await settle();

      expect(repository.requests, contains('cancel'));
      await bloc.close();
    });

    test('leaves the room when closed during the call', () async {
      final EmergencyCallBloc bloc = await inCallBloc(repository, hub);
      await bloc.close();
      await settle();

      expect(repository.requests, contains('leave'));
    });

    test('maps token errors', () async {
      repository.onToken = () async =>
          throw apiError(CallApiErrorCodes.zegoTokenUnavailable);
      var bloc = await ringingBloc(repository, hub);
      hub.send(hubEvent(CallHubEventType.callAccepted));
      var failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.tokenUnavailable);
      await bloc.close();

      repository.onToken = () async =>
          throw apiError(CallApiErrorCodes.callNotJoinable);
      repository.onGet = () async => callWith(CallStatus.cancelled);
      bloc = await ringingBloc(repository, hub);
      hub.send(hubEvent(CallHubEventType.callAccepted));
      failed = await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.cancelled);
      await bloc.close();
    });

    test('handles an accept that arrives before the create response', () async {
      final Completer<CallDetailModel> created = Completer();
      repository.onCreate = () => created.future;
      final EmergencyCallBloc bloc = buildBloc(repository, hub)
        ..add(const StartEmergencyCallEvent());
      await settle();

      hub.send(hubEvent(CallHubEventType.callAccepted));
      await settle();
      created.complete(callWith(CallStatus.pending));

      await waitFor<EmergencyCallInCallState>(bloc);
      await bloc.close();
    });

    test('polls the status when the hub is unavailable', () async {
      hub.failToConnect = true;
      repository.onGet = () async => callWith(CallStatus.accepted);
      final EmergencyCallBloc bloc = buildBloc(
        repository,
        hub,
        pollInterval: const Duration(milliseconds: 10),
      )..add(const StartEmergencyCallEvent());

      await waitFor<EmergencyCallInCallState>(bloc);
      expect(repository.requests, contains('get'));
      await bloc.close();
    });

    test('checks for a missed call when no event arrives', () async {
      repository.onGet = () async => callWith(CallStatus.missed);
      final EmergencyCallBloc bloc = buildBloc(
        repository,
        hub,
        missedCheckDelay: const Duration(milliseconds: 20),
      )..add(const StartEmergencyCallEvent());

      final EmergencyCallFailedState failed =
          await waitFor<EmergencyCallFailedState>(bloc);
      expect(failed.failure, EmergencyCallFailure.missed);
      await bloc.close();
    });

    test('tracks the doctor leaving and ending the call', () async {
      repository.onGet = () async =>
          callWith(CallStatus.completed, duration: 300);
      final EmergencyCallBloc bloc = await inCallBloc(repository, hub);

      hub.send(hubEvent(CallHubEventType.participantLeft));
      await waitFor<EmergencyCallInCallState>(
        bloc,
        (state) => state.isDoctorDisconnected,
      );
      hub.send(hubEvent(CallHubEventType.participantJoined));
      await waitFor<EmergencyCallInCallState>(
        bloc,
        (state) => !state.isDoctorDisconnected,
      );

      hub.send(hubEvent(CallHubEventType.callEnded));
      final EmergencyCallEndedState ended =
          await waitFor<EmergencyCallEndedState>(bloc);
      expect(ended.call.durationInSeconds, 300);
      await bloc.close();
      expect(repository.requests, isNot(contains('leave')));
    });

    test('keeps the call open when Zego reports a dropped doctor', () async {
      repository.onGet = () async => callWith(CallStatus.active);
      final EmergencyCallBloc bloc = await inCallBloc(repository, hub);

      bloc.add(const EmergencyCallRemoteHangUpEvent());
      await waitFor<EmergencyCallInCallState>(
        bloc,
        (state) => state.isDoctorDisconnected,
      );

      repository.onGet = () async => callWith(CallStatus.completed);
      bloc.add(const EmergencyCallRemoteHangUpEvent());
      await waitFor<EmergencyCallEndedState>(bloc);
      await bloc.close();
    });

    test('submits the review and handles a repeat review', () async {
      var bloc = await inCallBloc(repository, hub);
      bloc.add(const EmergencyCallLocalHangUpEvent());
      await waitFor<EmergencyCallEndedState>(bloc);

      bloc.add(
        const SubmitEmergencyCallReviewEvent(rating: 5, comment: 'Great'),
      );
      await waitFor<EmergencyCallEndedState>(
        bloc,
        (state) => state.reviewStatus == EmergencyCallReviewStatus.submitted,
      );
      expect(repository.requests, contains('review:5:Great'));
      await bloc.close();

      repository.onReview = () async =>
          throw apiError(CallApiErrorCodes.reviewAlreadySubmitted);
      bloc = await inCallBloc(repository, hub);
      bloc.add(const EmergencyCallLocalHangUpEvent());
      await waitFor<EmergencyCallEndedState>(bloc);
      bloc.add(const SubmitEmergencyCallReviewEvent(rating: 4, comment: 'Ok'));
      await waitFor<EmergencyCallEndedState>(
        bloc,
        (state) =>
            state.reviewStatus == EmergencyCallReviewStatus.alreadySubmitted,
      );
      await bloc.close();

      repository.onReview = () async => throw apiError('VALIDATION_FAILED');
      bloc = await inCallBloc(repository, hub);
      bloc.add(const EmergencyCallLocalHangUpEvent());
      await waitFor<EmergencyCallEndedState>(bloc);
      bloc.add(const SubmitEmergencyCallReviewEvent(rating: 3, comment: 'Ok'));
      final EmergencyCallEndedState failed =
          await waitFor<EmergencyCallEndedState>(
            bloc,
            (state) => state.reviewErrorMessage != null,
          );
      expect(failed.reviewStatus, EmergencyCallReviewStatus.idle);
      await bloc.close();
    });

    test('returns a fresh token for renewal', () async {
      final EmergencyCallBloc bloc = await inCallBloc(repository, hub);
      expect(await bloc.renewToken(), 'zego-token');
      await bloc.close();
    });
  });

  test('formats call durations', () {
    expect(formatCallDuration(0), '0:00');
    expect(formatCallDuration(125), '2:05');
    expect(formatCallDuration(3725), '1:02:05');
  });

  group('EmergencyCallScreen', () {
    late FakeCallRepository repository;
    late FakeHub hub;

    setUp(() {
      repository = FakeCallRepository();
      hub = FakeHub();
    });

    testWidgets('rings and cancels after confirmation', (tester) async {
      await pumpCallScreen(tester, repository, hub);

      expect(find.text('Dr. Ahmed Ali'), findsOneWidget);
      expect(find.text('Calling…'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('cancel_call_button')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Cancel the call to the doctor?'), findsOneWidget);

      await tester.tap(find.text('Cancel call').last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));

      expect(repository.requests, contains('cancel'));
      expect(find.text('doctors list'), findsOneWidget);
    });

    testWidgets('shows the call view and a dropped-doctor notice', (
      tester,
    ) async {
      await pumpCallScreen(tester, repository, hub);

      hub.send(hubEvent(CallHubEventType.callAccepted));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('zego call view'), findsOneWidget);

      hub.send(hubEvent(CallHubEventType.participantLeft));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        find.text(
          "The doctor's connection dropped. Waiting for them to reconnect…",
        ),
        findsOneWidget,
      );
    });

    testWidgets('offers a retry after a rejected call', (tester) async {
      await pumpCallScreen(tester, repository, hub);

      hub.send(hubEvent(CallHubEventType.callRejected));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('The doctor declined the call'), findsOne);

      await tester.tap(find.text('Try again'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        repository.requests.where((r) => r.startsWith('create')),
        hasLength(2),
      );
      expect(find.text('Calling…'), findsOneWidget);
    });

    testWidgets('rates the doctor after the call', (tester) async {
      await pumpCallScreen(tester, repository, hub);
      hub.send(hubEvent(CallHubEventType.callAccepted));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      tester
          .element(find.text('zego call view'))
          .read<EmergencyCallBloc>()
          .add(const EmergencyCallLocalHangUpEvent());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Consultation ended'), findsOneWidget);
      expect(find.text('Call duration: 2:05'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('review_star_4')));
      await tester.pump();
      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('review_comment_field')),
          matching: find.byType(TextFormField),
        ),
        'Very helpful',
      );
      await tester.tap(find.byKey(const ValueKey('submit_review_button')));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      expect(repository.requests, contains('review:4:Very helpful'));
      expect(find.text('Thank you for your review'), findsOneWidget);
    });
  });
}
