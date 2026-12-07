import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/doctor_calls/presentation/bloc/doctor_calls_bloc.dart';
import 'package:app_health/features/doctor_calls/presentation/screens/doctor_home_screen.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/features/emergency_call/data/models/create_call_send_model.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_doctor_call_repository.dart';
import 'package:app_health/features/login/data/models/login_response_api_model.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const String callId = 'call-1';

CallDetailModel callWith(CallStatus status, {String id = callId}) =>
    CallDetailModel.fromJson({
      'id': id,
      'roomId': 'room-1',
      'status': status.apiValue,
      'patient': {'id': 'p', 'role': 'Patient', 'name': 'Sara Ali'},
    });

class FakeRepository implements BaseDoctorCallRepository {
  final List<String> requests = [];

  /// The server's view of the only call, or null when there is none.
  CallStatus? status;
  bool failToken = false;

  @override
  Future<List<CallDetailModel>> getMyCalls(CallStatus wanted) async =>
      status == wanted ? [callWith(wanted)] : [];

  @override
  Future<CallDetailModel> getCall(String id) async =>
      callWith(status ?? CallStatus.pending, id: id);

  @override
  Future<CallDetailModel> acceptCall(String id) async {
    requests.add('accept');
    if (status != CallStatus.pending) {
      throw ErrorApiModel(
        isMessageLocalizationKey: false,
        message: 'Not pending',
        code: 1004,
        apiErrorCode: 'CALL_NOT_PENDING',
      );
    }
    status = CallStatus.accepted;
    return callWith(CallStatus.accepted);
  }

  @override
  Future<CallDetailModel> rejectCall(String id) async {
    requests.add('reject');
    status = CallStatus.rejected;
    return callWith(CallStatus.rejected);
  }

  @override
  Future<CallTokenModel> getCallToken(String id) async {
    requests.add('token');
    if (failToken) throw Exception('no token');
    return const CallTokenModel(
      callId: callId,
      appId: 1,
      roomId: 'room-1',
      userId: 'u_doctor',
      token: 'zego-token',
      tokenExpirationSeconds: 3600,
    );
  }

  @override
  Future<CallDetailModel> joinCall(String id) async {
    requests.add('join');
    status = CallStatus.active;
    return callWith(CallStatus.active);
  }

  @override
  Future<CallDetailModel> endCall(String id) async {
    requests.add('end');
    status = CallStatus.completed;
    return callWith(CallStatus.completed);
  }

  @override
  Future<CallDetailModel> leaveCall(String id) async {
    requests.add('leave');
    return callWith(CallStatus.active);
  }

  @override
  Future<CallDetailModel> createCall(CreateCallSendModel sendModel) =>
      throw UnimplementedError();

  @override
  Future<CallDetailModel> cancelCall(String id) => throw UnimplementedError();

  @override
  Future<void> submitDoctorReview(SubmitReviewSendModel sendModel) =>
      throw UnimplementedError();
}

class FakeHub implements BaseCallHubService {
  final StreamController<CallHubEventModel> _events =
      StreamController<CallHubEventModel>.broadcast();
  bool failToConnect = false;
  bool disconnected = false;

  void send(CallHubEventType type, {String id = callId}) => _events.add(
    CallHubEventModel(
      type: type,
      callId: id,
      roomId: 'room-1',
      status: CallStatus.unknown,
    ),
  );

  @override
  Stream<CallHubEventModel> get events => _events.stream;

  @override
  Stream<void> get reconnected => const Stream.empty();

  @override
  Future<void> connect() async {
    if (failToConnect) throw Exception('hub unavailable');
  }

  @override
  Future<void> disconnect() async => disconnected = true;
}

DoctorCallsBloc buildBloc(
  FakeRepository repository,
  FakeHub hub, {
  bool granted = true,
  Duration poll = const Duration(minutes: 5),
}) => DoctorCallsBloc(
  repository: repository,
  hubService: hub,
  requestPermissions: () async => granted,
  pollInterval: poll,
)..add(const StartDoctorCallsEvent());

Future<T> waitFor<T extends DoctorCallsState>(
  DoctorCallsBloc bloc, [
  bool Function(T state)? where,
]) async {
  bool matches(DoctorCallsState s) => s is T && (where?.call(s) ?? true);
  if (matches(bloc.state)) return bloc.state as T;
  return await bloc.stream
          .firstWhere(matches)
          .timeout(const Duration(seconds: 2))
      as T;
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

/// A bloc that has an incoming call delivered by the hub.
Future<DoctorCallsBloc> ringing(FakeRepository repository, FakeHub hub) async {
  final DoctorCallsBloc bloc = buildBloc(repository, hub);
  await settle();
  repository.status = CallStatus.pending;
  hub.send(CallHubEventType.incomingCall);
  await waitFor<DoctorCallIncomingState>(bloc);
  return bloc;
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

void main() {
  late FakeRepository repository;
  late FakeHub hub;

  setUp(() {
    repository = FakeRepository();
    hub = FakeHub();
  });

  test('login marks an account with a doctor profile as a doctor', () {
    final LoginDataModel doctor = LoginDataModel.fromJson({
      'accessToken': 't',
      'role': 2,
      'doctor': {'doctorId': 'd', 'name': 'Dr. Omar', 'title': 'Consultant'},
    });
    final LoginDataModel patient = LoginDataModel.fromJson({
      'accessToken': 't',
      'role': 1,
    });

    expect(doctor.isDoctor, isTrue);
    expect(doctor.doctor!.name, 'Dr. Omar');
    expect(patient.isDoctor, isFalse);
  });

  test('accepts, joins and ends an incoming call', () async {
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    bloc.add(const AcceptDoctorCallEvent());
    bloc.add(const AcceptDoctorCallEvent());
    await waitFor<DoctorInCallState>(bloc);
    expect(repository.requests, ['accept', 'token']);

    bloc.add(const DoctorCallRoomJoinedEvent());
    await settle();
    bloc.add(const DoctorCallLocalHangUpEvent());
    final DoctorCallsWaitingState waiting =
        await waitFor<DoctorCallsWaitingState>(bloc);
    await settle();

    expect(waiting.notice, DoctorCallNotice.ended);
    expect(repository.requests, ['accept', 'token', 'join', 'end']);
    await bloc.close();
    expect(hub.disconnected, isTrue);
  });

  test('rejects an incoming call and does not show it again', () async {
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    bloc.add(const RejectDoctorCallEvent());
    await waitFor<DoctorCallsWaitingState>(bloc);
    // A stale list response still reporting the call.
    repository.status = CallStatus.pending;
    bloc.add(const RefreshDoctorCallsEvent());
    await settle();

    expect(repository.requests, contains('reject'));
    expect(bloc.state, isA<DoctorCallsWaitingState>());
    await bloc.close();
  });

  test('finds a call by polling when the hub is down', () async {
    hub.failToConnect = true;
    final DoctorCallsBloc bloc = buildBloc(
      repository,
      hub,
      poll: const Duration(milliseconds: 10),
    );
    await waitFor<DoctorCallsWaitingState>(bloc, (s) => !s.isLive);
    repository.status = CallStatus.pending;

    final DoctorCallIncomingState incoming =
        await waitFor<DoctorCallIncomingState>(bloc);
    expect(incoming.call.patient!.name, 'Sara Ali');
    await bloc.close();
  });

  test('closes the incoming call when the patient cancels', () async {
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    hub.send(CallHubEventType.callCancelled, id: 'other');
    await settle();
    expect(bloc.state, isA<DoctorCallIncomingState>());

    repository.status = CallStatus.cancelled;
    hub.send(CallHubEventType.callCancelled);
    final DoctorCallsWaitingState waiting =
        await waitFor<DoctorCallsWaitingState>(bloc);
    expect(waiting.notice, DoctorCallNotice.cancelled);
    await bloc.close();
  });

  test('reports a call that was cancelled just before accepting', () async {
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    repository.status = CallStatus.cancelled;
    bloc.add(const AcceptDoctorCallEvent());

    final DoctorCallsWaitingState waiting =
        await waitFor<DoctorCallsWaitingState>(bloc);
    expect(waiting.notice, DoctorCallNotice.cancelled);
    expect(repository.requests, ['accept']);
    await bloc.close();
  });

  test('keeps the call when permissions are denied', () async {
    repository.status = CallStatus.pending;
    final DoctorCallsBloc bloc = buildBloc(repository, hub, granted: false);
    await waitFor<DoctorCallIncomingState>(bloc);
    bloc.add(const AcceptDoctorCallEvent());

    await waitFor<DoctorCallIncomingState>(bloc, (s) => s.isPermissionDenied);
    expect(repository.requests, isEmpty);
    await bloc.close();
  });

  test('ends the call when no token can be fetched', () async {
    repository.failToken = true;
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    bloc.add(const AcceptDoctorCallEvent());

    final DoctorCallsWaitingState waiting =
        await waitFor<DoctorCallsWaitingState>(bloc);
    expect(waiting.notice, DoctorCallNotice.connectionFailed);
    expect(repository.requests, ['accept', 'token', 'end']);
    await bloc.close();
  });

  test('offers to rejoin an ongoing call without accepting again', () async {
    repository.status = CallStatus.active;
    final DoctorCallsBloc bloc = buildBloc(repository, hub);
    await waitFor<DoctorCallIncomingState>(bloc, (s) => s.isOngoing);
    bloc.add(const AcceptDoctorCallEvent());
    await waitFor<DoctorInCallState>(bloc);
    expect(repository.requests, ['token']);

    await bloc.close();
    await settle();
    expect(repository.requests, ['token', 'leave']);
  });

  test('follows the patient leaving and ending the call', () async {
    final DoctorCallsBloc bloc = await ringing(repository, hub);
    bloc.add(const AcceptDoctorCallEvent());
    await waitFor<DoctorInCallState>(bloc);

    hub.send(CallHubEventType.participantLeft);
    await waitFor<DoctorInCallState>(bloc, (s) => s.isPatientDisconnected);
    hub.send(CallHubEventType.participantJoined);
    await waitFor<DoctorInCallState>(bloc, (s) => !s.isPatientDisconnected);
    hub.send(CallHubEventType.callEnded);
    await waitFor<DoctorCallsWaitingState>(bloc);

    await bloc.close();
    expect(repository.requests, isNot(contains('leave')));
  });

  testWidgets('shows an incoming call and opens the video view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    repository.status = CallStatus.pending;

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: const [
            _Delegate(),
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          home: DoctorHomeScreen(
            repository: repository,
            hubService: hub,
            requestPermissions: () async => true,
            onLogout: () {},
            callViewBuilder: (_, _) => const Text('zego call view'),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Incoming video call'), findsOneWidget);
    expect(find.text('Sara Ali'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('doctor_accept_button')));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('zego call view'), findsOneWidget);

    // Dispose the screen so the poll timer is cancelled.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 50));
  });
}
