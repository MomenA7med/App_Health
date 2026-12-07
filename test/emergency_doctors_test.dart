import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctor_filter_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';
import 'package:app_health/features/emergency_doctors/domain/repositories/base_emergency_doctors_repository.dart';
import 'package:app_health/features/emergency_doctors/domain/usecases/get_emergency_doctors_use_case.dart';
import 'package:app_health/features/emergency_doctors/presentation/bloc/emergency_doctors_bloc.dart';
import 'package:app_health/features/emergency_doctors/presentation/screens/emergency_doctors_screen.dart';
import 'package:app_health/features/emergency_doctors/presentation/widgets/emergency_doctor_card_widget.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

const String specialtyId = 'b4e2d3c5-6f7a-4890-b123-456789abcdef';

Map<String, dynamic> doctorJson(String id, {bool general = false}) => {
  'id': id,
  'specialtyId': general ? 'general-id' : specialtyId,
  'name': 'Doctor $id',
  'title': 'Title',
  'gender': 'Male',
  'ratingAverage': 4.9,
  'totalReviews': 126,
  'isAvailableNow': true,
  'isGeneralPractitioner': general,
  'isFavorite': false,
  'avatarUrl': null,
  'consultationChannel': {'code': 'in_app_video', 'callType': 'Video'},
};

EmergencyDoctorsResponseModel response({
  List<Map<String, dynamic>> items = const [],
  List<Map<String, dynamic>> suggestions = const [],
  int page = 1,
  int? totalCount,
}) => EmergencyDoctorsResponseModel.fromJson({
  'success': true,
  'data': {
    'items': items,
    'suggestions': suggestions,
    'page': page,
    'pageSize': 10,
    'totalCount': totalCount ?? items.length,
  },
});

class FakeRepository implements BaseEmergencyDoctorsRepository {
  FakeRepository(this.handler);

  Future<EmergencyDoctorsResponseModel> Function(EmergencyDoctorsSendModel)
  handler;
  final List<EmergencyDoctorsSendModel> requests = [];

  @override
  Future<EmergencyDoctorsResponseModel> getEmergencyDoctors(
    EmergencyDoctorsSendModel sendModel,
  ) {
    requests.add(sendModel);
    return handler(sendModel);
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

Future<void> pumpScreen(WidgetTester tester, FakeRepository repository) async {
  tester.view.physicalSize = const Size(375, 812);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, _) => MaterialApp(
        localizationsDelegates: const [
          _Delegate(),
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: EmergencyDoctorsScreen(
          specialtyId: specialtyId,
          specialtyName: 'Internal Medicine',
          repository: repository,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('models', () {
    test('parses the response', () {
      final model = response(items: [doctorJson('1')], totalCount: 21);

      expect(model.items.single.ratingAverage, 4.9);
      expect(model.items.single.consultationChannel!.isInAppVideo, isTrue);
      expect(model.metaApiModel.totalPages, 3);
    });

    test('handles missing data', () {
      final model = EmergencyDoctorsResponseModel.fromJson({'success': false});

      expect(model.items, isEmpty);
      expect(model.suggestions, isEmpty);
      expect(model.metaApiModel.total, 0);
    });

    test('omits default query parameters', () {
      const model = EmergencyDoctorsSendModel(specialtyId: specialtyId);

      expect(model.toMap(), {
        'specialtyId': specialtyId,
        'page': 1,
        'pageSize': 10,
      });
    });

    test('maps search, filters and sort', () {
      const model = EmergencyDoctorsSendModel(
        specialtyId: specialtyId,
        search: ' omar ',
        gender: EmergencyDoctorGender.female,
        minimumRating: EmergencyDoctorMinimumRating.fourAndHalfAndAbove,
        sortBy: EmergencyDoctorSort.mostReviewed,
        page: 2,
      );

      expect(model.toMap(), {
        'specialtyId': specialtyId,
        'search': 'omar',
        'genderFilter': 2,
        'minimumRatingFilter': 2,
        'sortBy': 2,
        'page': 2,
        'pageSize': 10,
      });
    });
  });

  group('bloc', () {
    EmergencyDoctorsBloc blocFor(FakeRepository repository) =>
        EmergencyDoctorsBloc(
          getEmergencyDoctorsUseCase: GetEmergencyDoctorsUseCase(repository),
        );
    const request = GetEmergencyDoctorsEvent(
      EmergencyDoctorsSendModel(specialtyId: specialtyId),
    );

    test('emits loading then loaded', () async {
      final bloc = blocFor(FakeRepository((_) async => response()));
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<EmergencyDoctorsLoadingState>(),
          isA<EmergencyDoctorsLoadedState>(),
        ]),
      );
      bloc.add(request);
      await expectation;
      await bloc.close();
    });

    test('emits the API error', () async {
      final bloc = blocFor(
        FakeRepository(
          (_) async => throw ErrorApiModel(
            isMessageLocalizationKey: false,
            message: 'Server down',
            code: 500,
          ),
        ),
      );
      final expectation = expectLater(
        bloc.stream,
        emitsThrough(
          isA<EmergencyDoctorsErrorState>().having(
            (s) => s.errorMessage,
            'message',
            'Server down',
          ),
        ),
      );
      bloc.add(request);
      await expectation;
      await bloc.close();
    });

    test('drops a response replaced by a newer request', () async {
      final pending = <Completer<EmergencyDoctorsResponseModel>>[];
      final bloc = blocFor(
        FakeRepository((_) {
          pending.add(Completer());
          return pending.last.future;
        }),
      );
      final loaded = <String>[];
      final subscription = bloc.stream.listen((state) {
        if (state is EmergencyDoctorsLoadedState) {
          loaded.add(state.response.items.single.id);
        }
      });

      bloc
        ..add(request)
        ..add(request);
      await pumpEventQueue();
      pending[1].complete(response(items: [doctorJson('new')]));
      pending[0].complete(response(items: [doctorJson('old')]));
      await pumpEventQueue();

      expect(loaded, ['new']);
      await subscription.cancel();
      await bloc.close();
    });

    test('toggles favorite locally', () async {
      final bloc = blocFor(FakeRepository((_) async => response()));
      final doctor = EmergencyDoctorModel.fromJson(doctorJson('1'));

      bloc.add(ToggleEmergencyDoctorFavoriteEvent(doctor));
      await pumpEventQueue();

      expect(bloc.isFavorite(doctor), isTrue);
      await bloc.close();
    });
  });

  group('screen', () {
    testWidgets('splits specialists and general practitioners', (tester) async {
      await pumpScreen(
        tester,
        FakeRepository(
          (_) async => response(
            items: [doctorJson('1')],
            suggestions: [doctorJson('2', general: true)],
          ),
        ),
      );

      expect(find.text('Internal Medicine Emergency'), findsOneWidget);
      expect(find.text('Internal Medicine Doctors'), findsOneWidget);
      expect(find.text('General Practitioners'), findsOneWidget);
      expect(find.byType(EmergencyDoctorCardWidget), findsNWidgets(2));
      expect(find.text('Choose another specialty'), findsNothing);
    });

    testWidgets('shows the fallback when there is no specialist', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        FakeRepository(
          (_) async => response(suggestions: [doctorJson('2', general: true)]),
        ),
      );

      expect(
        find.text('No Internal Medicine doctor is available right now'),
        findsOneWidget,
      );
      expect(find.text('Choose another specialty'), findsOneWidget);
    });

    testWidgets('shows the empty state without filter and sort', (
      tester,
    ) async {
      await pumpScreen(tester, FakeRepository((_) async => response()));

      expect(find.text('No doctors are available right now'), findsOneWidget);
      expect(find.text('Choose another specialty'), findsOneWidget);
      expect(find.text('Sort'), findsNothing);
    });

    testWidgets('shows the error and retries', (tester) async {
      bool fail = true;
      final repository = FakeRepository((_) async {
        if (fail) {
          throw ErrorApiModel(
            isMessageLocalizationKey: false,
            message: 'Server down',
            code: 500,
          );
        }
        return response(items: [doctorJson('1')]);
      });
      // The toast plugin has no implementation in tests.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('PonnamKarthik/fluttertoast'),
        (_) async => true,
      );
      await pumpScreen(tester, repository);
      expect(find.text('Server down'), findsOneWidget);

      fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Doctor 1'), findsOneWidget);
      // Let the error toast timer finish.
      await tester.pump(const Duration(seconds: 10));
    });

    testWidgets('appends the next page and keeps it after a favorite tap', (
      tester,
    ) async {
      final repository = FakeRepository((model) async {
        final start = (model.page - 1) * 10;
        return response(
          items: [
            for (int i = start; i < (model.page == 1 ? 10 : 12); i++)
              doctorJson('$i'),
          ],
          page: model.page,
          totalCount: 12,
        );
      });
      await pumpScreen(tester, repository);

      for (int i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
        await tester.pumpAndSettle();
      }

      expect(repository.requests.map((r) => r.page), [1, 2]);
      expect(find.byType(EmergencyDoctorCardWidget), findsNWidgets(12));

      await tester.tap(find.byIcon(Icons.favorite_border_rounded).last);
      await tester.pumpAndSettle();

      expect(find.byType(EmergencyDoctorCardWidget), findsNWidgets(12));
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });

    testWidgets('applying a sort reloads from page one', (tester) async {
      final repository = FakeRepository(
        (_) async => response(items: [doctorJson('1')]),
      );
      await pumpScreen(tester, repository);

      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Highest rated'));
      await tester.tap(find.text('Apply Sorting'));
      await tester.pumpAndSettle();

      expect(repository.requests.last.sortBy, EmergencyDoctorSort.highestRated);
      expect(repository.requests.last.page, 1);
      expect(find.byType(EmergencyDoctorCardWidget), findsOneWidget);
    });
  });
}
