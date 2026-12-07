import 'dart:async';

import 'package:app_health/features/call_push/data/datasources/call_push_background.dart';
import 'package:app_health/features/call_push/data/datasources/call_push_store.dart';
import 'package:app_health/features/call_push/data/datasources/call_ringer.dart';
import 'package:app_health/features/call_push/data/models/call_push_model.dart';
import 'package:app_health/features/doctor_calls/presentation/bloc/doctor_calls_bloc.dart';
import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/data/models/call_hub_event_model.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'doctor_calls_test.dart' show FakeHub, FakeRepository, callId;

class FakeRinger implements BaseCallRinger {
  final StreamController<CallRingerEvent> _events =
      StreamController<CallRingerEvent>.broadcast();
  final List<String> log = [];
  String? accepted;

  void send(CallRingerAction action, {String id = callId}) =>
      _events.add(CallRingerEvent(action, id));

  @override
  Stream<CallRingerEvent> get events => _events.stream;

  @override
  Future<String?> acceptedCallId() async => accepted;

  @override
  Future<void> show({
    required String callId,
    required String callerName,
  }) async => log.add('show $callerName');

  @override
  Future<void> answered(String callId) async => log.add('answered');

  @override
  Future<void> connected(String callId) async => log.add('connected');

  @override
  Future<void> dismiss(String callId) async => log.add('dismiss');

  @override
  Future<void> requestPermissions() async {}
}

class FakeStore extends CallPushStore {
  bool isDoctor = true;

  FakeStore() : super(LocalStorageManager());

  @override
  Future<bool> isDoctorSignedIn() async => isDoctor;
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  final DateTime now = DateTime.utc(2026, 11, 26, 10, 30);
  Map<String, dynamic> data(String type) => {
    'type': type,
    'callId': callId,
    'patientName': 'Sara Ali',
    'expiresAt': '2026-11-26T10:31:00Z',
  };

  group('push data', () {
    test('parses a call push and ignores anything else', () {
      final CallPushModel push = CallPushModel.fromData(data('IncomingCall'))!;
      expect(push.type, CallPushType.incomingCall);
      expect(push.patientName, 'Sara Ali');
      expect(push.isExpired(now), isFalse);
      expect(push.isExpired(now.add(const Duration(minutes: 2))), isTrue);
      expect(CallPushModel.fromData({'type': 'IncomingCall'}), isNull);
      expect(CallPushModel.fromData(data('Promotion')), isNull);
    });

    test('rings only a signed-in doctor for a fresh call', () async {
      final FakeRinger ringer = FakeRinger();
      final FakeStore store = FakeStore();
      Future<void> deliver(String type, DateTime at) =>
          handleCallPush(data(type), store: store, ringer: ringer, now: at);

      await deliver('IncomingCall', now);
      await deliver('IncomingCall', now.add(const Duration(minutes: 2)));
      store.isDoctor = false;
      await deliver('IncomingCall', now);
      expect(ringer.log, ['show Sara Ali']);

      await deliver('CallCancelled', now);
      await deliver('CallMissed', now);
      expect(ringer.log.skip(1), ['dismiss', 'dismiss']);
    });

    test('remembers dismissed calls whatever the id case', () async {
      SharedPreferences.setMockInitialValues({});
      final CallPushStore store = CallPushStore(LocalStorageManager());
      await store.markDismissed('ABC');
      expect(await store.isDismissed('abc'), isTrue);
      expect(await store.isDismissed('other'), isFalse);
    });
  });

  group('doctor calls with the system call screen', () {
    late FakeRepository repository;
    late FakeHub hub;
    late FakeRinger ringer;
    late DoctorCallsBloc bloc;

    setUp(() {
      repository = FakeRepository();
      hub = FakeHub();
      ringer = FakeRinger();
      bloc = DoctorCallsBloc(
        repository: repository,
        hubService: hub,
        ringer: ringer,
        requestPermissions: () async => true,
        pollInterval: const Duration(hours: 1),
      );
    });

    tearDown(() => bloc.close());

    Future<void> start() async {
      bloc.add(const StartDoctorCallsEvent());
      await settle();
    }

    Future<void> ring() async {
      await start();
      repository.status = CallStatus.pending;
      hub.send(CallHubEventType.incomingCall);
      await settle();
    }

    test('rings for a call from the hub', () async {
      await ring();
      expect(bloc.state, isA<DoctorCallIncomingState>());
      expect(ringer.log, ['show Sara Ali']);
    });

    test('answers a call accepted before the app opened', () async {
      repository.status = CallStatus.pending;
      ringer.accepted = callId;
      await start();
      expect(bloc.state, isA<DoctorInCallState>());
      expect(repository.requests, ['accept', 'token']);
    });

    test('answers a call accepted on the system screen', () async {
      await ring();
      ringer.send(CallRingerAction.accepted, id: callId.toUpperCase());
      await settle();
      expect(bloc.state, isA<DoctorInCallState>());
      bloc.add(const DoctorCallRoomJoinedEvent());
      await settle();
      expect(ringer.log, contains('connected'));
    });

    test('does not join a cancelled call', () async {
      await start();
      repository.status = CallStatus.cancelled;
      ringer.send(CallRingerAction.accepted);
      await settle();
      expect(
        (bloc.state as DoctorCallsWaitingState).notice,
        DoctorCallNotice.cancelled,
      );
      expect(repository.requests, isEmpty);
      expect(ringer.log, ['dismiss']);
    });

    test('clears the screen after a decline, rejecting nothing here', () async {
      await ring();
      ringer.send(CallRingerAction.declined);
      await settle();
      expect(bloc.state, isA<DoctorCallsWaitingState>());
      // CallPushService is what tells the server.
      expect(repository.requests, isEmpty);
    });

    test('ends the consultation from the system call controls', () async {
      await ring();
      bloc.add(const AcceptDoctorCallEvent());
      await settle();
      ringer.send(CallRingerAction.ended);
      await settle();
      expect(bloc.state, isA<DoctorCallsWaitingState>());
      expect(repository.requests.last, 'end');
    });

    test('stops ringing when the patient cancels', () async {
      await ring();
      repository.status = CallStatus.cancelled;
      hub.send(CallHubEventType.callCancelled);
      await settle();
      expect(ringer.log.last, 'dismiss');
    });
  });
}
