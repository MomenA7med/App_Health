import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/core/data/models/meta/paging_send_model.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_filter_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_centers_response_model.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_profile_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_specialties_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_centers_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/toggle_medical_center_favorite_use_case.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_center_details_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_center_specialties_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_centers_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_center_details_screen.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_centers_list_screen.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_center_specialties_screen.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const String centerId = '5f1c0a52-98c1-4a39-8f0e-6a2f6a3f4b10';

Map<String, dynamic> centerJson(String id, {bool favorite = false}) => {
  'id': id,
  'name': 'مركز الرعاية الطبي',
  'coverUrl': null,
  'logoUrl': null,
  'ratingAverage': 4.9,
  'totalReviews': 126,
  'address': 'مدينة نصر، شارع الطيران',
  'governorateId': 'g1',
  'governorateName': 'القاهرة',
  'areaId': 'a1',
  'areaName': 'مدينة نصر',
  'distanceKm': 1.2,
  'distanceLabel': '١٫٢ كم',
  'acceptsInsurance': true,
  'insuranceLabel': 'يقبل تأمينك',
  'isOpenNow': true,
  'openStatusLabel': 'مفتوح الآن',
  'specialtiesCount': 12,
  'specialtiesCountLabel': '١٢ تخصصًا',
  'isFavorite': favorite,
};

MedicalCentersResponseModel listResponse(
  List<Map<String, dynamic>> items, {
  int totalCount = 0,
  int page = 1,
}) => MedicalCentersResponseModel.fromJson({
  'success': true,
  'data': {
    'items': items,
    'page': page,
    'pageSize': 10,
    'totalCount': totalCount == 0 ? items.length : totalCount,
  },
});

MedicalCenterProfileModel profileModel({bool favorite = false}) =>
    MedicalCenterProfileModel.fromJson({
      'success': true,
      'data': {
        'header': centerJson(centerId, favorite: favorite),
        'specialties': [
          {'id': 's1', 'name': 'الأطفال', 'iconUrl': null},
          {'id': 's2', 'name': 'الباطنة', 'iconUrl': null},
        ],
        'about': {
          'aboutText': 'مركز طبي يضم عيادات الباطنة والأطفال.',
          'workingHoursSchedule': [
            {
              'dayLabel': 'السبت إلى الخميس',
              'timeLabel': '٩ ص - ٩ م',
              'isClosed': false,
            },
            {'dayLabel': 'الجمعة', 'timeLabel': '', 'isClosed': true},
          ],
          'workingHoursNote': 'تختلف مواعيد العيادات حسب التخصص.',
          'facilitiesAndServices': ['مواقف سيارات', 'صيدلية'],
        },
        'insurance': {
          'companies': [
            {'id': 'i1', 'name': 'ميد نت', 'logoUrl': null},
          ],
        },
      },
    });

class FakeRepository implements BaseMedicalCentersRepository {
  Future<MedicalCentersResponseModel> Function() onList = () async =>
      listResponse([centerJson('c1'), centerJson('c2')], totalCount: 2);
  Future<MedicalCenterProfileModel> Function() onProfile = () async =>
      profileModel();
  Future<MedicalCenterFavoriteResponseModel> Function(String id) onFavorite =
      (id) async => MedicalCenterFavoriteResponseModel(
        medicalCenterId: id,
        isFavorite: true,
      );
  Future<MedicalCenterSpecialtiesResponseModel> Function(String? search)
  onSpecialties = (_) async => const MedicalCenterSpecialtiesResponseModel(
    data: [
      MedicalCenterSpecialtyModel(id: '', name: 'الكل', isAll: true),
      MedicalCenterSpecialtyModel(id: 's1', name: 'طب الأطفال'),
    ],
  );

  final List<MedicalCenterListSendModel> listQueries = [];
  final List<String?> specialtySearches = [];

  @override
  Future<MedicalCentersResponseModel> getMedicalCentersApi(
    MedicalCenterListSendModel sendModel,
  ) {
    listQueries.add(sendModel);
    return onList();
  }

  @override
  Future<MedicalCenterProfileModel> getProfileApi(String id) => onProfile();

  @override
  Future<MedicalCenterFavoriteResponseModel> toggleFavoriteApi(String id) =>
      onFavorite(id);

  @override
  Future<MedicalCenterSpecialtiesResponseModel> getSpecialtiesApi(
    String? search,
  ) {
    specialtySearches.add(search);
    return onSpecialties(search);
  }

  @override
  Future<GovernoratesResponseModel> getGovernoratesApi() =>
      throw UnimplementedError();

  @override
  Future<InsuranceCompaniesResponseModel> getInsuranceCompaniesApi() =>
      throw UnimplementedError();
}

ErrorApiModel apiError(String message) => ErrorApiModel(
  isMessageLocalizationKey: false,
  message: message,
  messageList: [message],
  code: 500,
);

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

Future<void> pumpScreen(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(375, 900);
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
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('models', () {
    test('center card keeps the backend labels', () {
      final model = listResponse([
        centerJson('c1', favorite: true),
      ]).items.first;
      expect(model.name, 'مركز الرعاية الطبي');
      expect(model.distanceLabel, '١٫٢ كم');
      expect(model.insuranceLabel, 'يقبل تأمينك');
      expect(model.openStatusLabel, 'مفتوح الآن');
      expect(model.specialtiesCountLabel, '١٢ تخصصًا');
      expect(model.isFavorite, isTrue);
      expect(model.locationLine, 'مدينة نصر، القاهرة');
      expect(model.copyWith(isFavorite: false).isFavorite, isFalse);
    });

    test('list response keeps paging and tolerates missing data', () {
      final model = listResponse([centerJson('c1')], totalCount: 25, page: 2);
      expect(model.page, 2);
      expect(model.totalCount, 25);
      final empty = MedicalCentersResponseModel.fromJson({'success': true});
      expect(empty.items, isEmpty);
      expect(empty.page, 1);
    });

    test('specialties response flags the "all" item', () {
      final model = MedicalCenterSpecialtiesResponseModel.fromJson({
        'data': [
          {'id': 'x', 'name': 'الكل', 'nameEn': 'All', 'isAll': true},
          {'id': 's1', 'name': 'الأسنان', 'iconUrl': 'https://x/y.svg'},
        ],
      });
      expect(model.data.first.isAll, isTrue);
      expect(model.data.first.localizedName('en'), 'All');
      expect(model.data.first.localizedName('ar'), 'الكل');
      expect(model.data.last.iconUrl, 'https://x/y.svg');
    });

    test('profile parses specialties, about and insurance', () {
      final profile = profileModel();
      expect(profile.header.id, centerId);
      expect(profile.specialties.map((e) => e.name), ['الأطفال', 'الباطنة']);
      expect(profile.workingHours.last.isClosed, isTrue);
      expect(profile.workingHoursNote, isNotEmpty);
      expect(profile.facilitiesAndServices, ['مواقف سيارات', 'صيدلية']);
      expect(profile.insuranceCompanies.single.name, 'ميد نت');
    });

    test('send model only sends the filled query parameters', () {
      final send = MedicalCenterListSendModel(
        pagination: PagingListSendModel(pageNumber: 1, pageSize: 10),
      );
      expect(send.toMap(), {'page': 1, 'pageSize': 10});

      send
        ..pagination.searchText = 'نور'
        ..sortBy = HospitalSortOption.nearest.medicalCenterApiValue
        ..specialtyId = 's1'
        ..governorateId = 'g1'
        ..areaId = ''
        ..insuranceCompanyId = 'i1'
        ..locationStrategy = 1;
      expect(send.toMap(), {
        'page': 1,
        'pageSize': 10,
        'search': 'نور',
        'sortBy': 'Nearest',
        'specialtyId': 's1',
        'governorateId': 'g1',
        'insuranceCompanyId': 'i1',
        'locationStrategy': 1,
      });
      expect(
        HospitalSortOption.highestRated.medicalCenterApiValue,
        'HighestRating',
      );
    });

    test('filter counts active filters and can be cleared', () {
      expect(MedicalCenterFilterModel.initial.hasActiveFilters, isFalse);
      const filter = MedicalCenterFilterModel(
        governorate: 'القاهرة',
        governorateId: 'g1',
        specialtyId: 's1',
        insuranceCompanyId: 'i1',
      );
      expect(filter.activeFiltersCount, 3);
      final cleared = filter.copyWith(
        clearGovernorate: true,
        clearSpecialty: true,
        clearInsurance: true,
      );
      expect(cleared.hasActiveFilters, isFalse);
    });
  });

  group('MedicalCentersBloc', () {
    late FakeRepository repo;
    late MedicalCentersBloc bloc;

    MedicalCenterListSendModel query(int page) => MedicalCenterListSendModel(
      pagination: PagingListSendModel(pageNumber: page, pageSize: 10),
    );

    setUp(() {
      repo = FakeRepository();
      bloc = MedicalCentersBloc(
        getMedicalCentersUseCase: GetMedicalCentersUseCase(repo),
        toggleFavoriteUseCase: ToggleMedicalCenterFavoriteUseCase(repo),
      );
    });

    tearDown(() => bloc.close());

    test('first page emits loading then loaded with meta', () async {
      final states = <MedicalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetMedicalCentersEvent(sendModel: query(1)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.first, isA<MedicalCentersLoadingState>());
      final loaded = states.last as MedicalCentersLoadedState;
      expect(loaded.response.items, hasLength(2));
      expect(loaded.response.metaUiModel.total, 2);
      expect(loaded.response.metaUiModel.hasNext, isFalse);
    });

    test('next pages emit the paging loading state', () async {
      final states = <MedicalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetMedicalCentersEvent(sendModel: query(2)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(states.first, isA<MedicalCentersPagingLoadingState>());
    });

    test('failure emits the server message', () async {
      repo.onList = () async => throw apiError('boom');
      final states = <MedicalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetMedicalCentersEvent(sendModel: query(1)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect((states.last as MedicalCentersErrorState).message, 'boom');
    });

    test('favorite toggle stores the value confirmed by the server', () async {
      expect(bloc.isFavorite('c1', false), isFalse);
      bloc.add(ToggleMedicalCenterFavoriteEvent('c1'));
      final state = await bloc.stream.firstWhere(
        (s) => s is MedicalCenterFavoriteChangedState,
      );
      expect((state as MedicalCenterFavoriteChangedState).isFavorite, isTrue);
      expect(bloc.isFavorite('c1', false), isTrue);
    });

    test('favorite failure keeps the previous value and reports it', () async {
      repo.onFavorite = (_) async => throw apiError('no auth');
      bloc.add(ToggleMedicalCenterFavoriteEvent('c1'));
      final state = await bloc.stream.firstWhere(
        (s) => s is MedicalCenterFavoriteErrorState,
      );
      expect((state as MedicalCenterFavoriteErrorState).message, 'no auth');
      expect(bloc.isFavorite('c1', false), isFalse);
    });
  });

  group('MedicalCenterDetailsBloc', () {
    late FakeRepository repo;
    late MedicalCenterDetailsBloc bloc;

    setUp(() {
      repo = FakeRepository();
      bloc = MedicalCenterDetailsBloc(
        getProfileUseCase: GetMedicalCenterProfileUseCase(repo),
        toggleFavoriteUseCase: ToggleMedicalCenterFavoriteUseCase(repo),
      );
    });

    tearDown(() => bloc.close());

    test('fetch loads the profile and tabs can change', () async {
      bloc.add(const FetchMedicalCenterDetailsEvent(centerId));
      final loaded =
          await bloc.stream.firstWhere(
                (s) => s is MedicalCenterDetailsLoadedState,
              )
              as MedicalCenterDetailsLoadedState;
      expect(loaded.profile.header.id, centerId);
      expect(loaded.activeTab, 0);

      bloc.add(const ChangeMedicalCenterTabEvent(2));
      final changed =
          await bloc.stream.firstWhere(
                (s) => s is MedicalCenterDetailsLoadedState && s.activeTab == 2,
              )
              as MedicalCenterDetailsLoadedState;
      expect(changed.activeTab, 2);
    });

    test('fetch failure emits the error state', () async {
      repo.onProfile = () async => throw apiError('not found');
      bloc.add(const FetchMedicalCenterDetailsEvent(centerId));
      final state =
          await bloc.stream.firstWhere(
                (s) => s is MedicalCenterDetailsErrorState,
              )
              as MedicalCenterDetailsErrorState;
      expect(state.message, 'not found');
    });

    test(
      'favorite toggle uses the server value, failure reports once',
      () async {
        bloc.add(const FetchMedicalCenterDetailsEvent(centerId));
        await bloc.stream.firstWhere(
          (s) => s is MedicalCenterDetailsLoadedState,
        );

        bloc.add(const ToggleMedicalCenterDetailsFavoriteEvent());
        final on =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is MedicalCenterDetailsLoadedState &&
                      !s.isToggling &&
                      s.isFavorite,
                )
                as MedicalCenterDetailsLoadedState;
        expect(on.favoriteError, isNull);

        repo.onFavorite = (_) async => throw apiError('offline');
        bloc.add(const ToggleMedicalCenterDetailsFavoriteEvent());
        final failed =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is MedicalCenterDetailsLoadedState &&
                      s.favoriteError != null,
                )
                as MedicalCenterDetailsLoadedState;
        expect(failed.favoriteError, 'offline');
        expect(failed.isFavorite, isTrue);
      },
    );
  });

  group('MedicalCenterSpecialtiesBloc', () {
    test('loads specialties and reports failures', () async {
      final repo = FakeRepository();
      final bloc = MedicalCenterSpecialtiesBloc(
        getSpecialtiesUseCase: GetMedicalCenterSpecialtiesUseCase(repo),
      );
      addTearDown(bloc.close);

      bloc.add(GetMedicalCenterSpecialtiesEvent(search: 'ط'));
      final loaded =
          await bloc.stream.firstWhere(
                (s) => s is MedicalCenterSpecialtiesLoadedState,
              )
              as MedicalCenterSpecialtiesLoadedState;
      expect(loaded.specialties, hasLength(2));
      expect(repo.specialtySearches, ['ط']);

      repo.onSpecialties = (_) async => throw apiError('down');
      bloc.add(GetMedicalCenterSpecialtiesEvent());
      final error =
          await bloc.stream.firstWhere(
                (s) => s is MedicalCenterSpecialtiesErrorState,
              )
              as MedicalCenterSpecialtiesErrorState;
      expect(error.message, 'down');
    });
  });

  group('screens', () {
    testWidgets('specialties screen lists "الكل" first and opens the list', (
      tester,
    ) async {
      final repo = FakeRepository();
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MedicalCenterSpecialtiesScreen(repository: repo),
          ),
          GoRoute(
            path: '/medical-centers-list',
            builder: (_, state) {
              final extra = state.extra as Map<String, dynamic>;
              return Scaffold(
                body: Text(
                  'LIST ${extra['specialtyId']} ${extra['specialtyName']}',
                ),
              );
            },
          ),
        ],
      );
      tester.view.physicalSize = const Size(375, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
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

      expect(find.text('Choose the center specialty'), findsOneWidget);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('طب الأطفال'), findsOneWidget);

      await tester.tap(find.text('طب الأطفال'));
      await tester.pumpAndSettle();
      expect(find.text('LIST s1 طب الأطفال'), findsOneWidget);
    });

    testWidgets('specialties screen shows the error with retry', (
      tester,
    ) async {
      final repo = FakeRepository()
        ..onSpecialties = (_) async => throw apiError('network down');
      await pumpScreen(
        tester,
        MedicalCenterSpecialtiesScreen(repository: repo),
      );
      expect(find.text('network down'), findsOneWidget);

      repo.onSpecialties = (_) async =>
          const MedicalCenterSpecialtiesResponseModel(
            data: [MedicalCenterSpecialtyModel(id: 's1', name: 'الأسنان')],
          );
      await tester.tap(find.byType(ElevatedButton).first);
      await tester.pumpAndSettle();
      expect(find.text('الأسنان'), findsOneWidget);
    });

    testWidgets('details screen shows header and the three tabs', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        MedicalCenterDetailsScreen(id: centerId, repository: FakeRepository()),
      );

      expect(find.text('مركز الرعاية الطبي'), findsOneWidget);
      expect(find.text('Accepts insurance'), findsOneWidget);
      expect(find.text('مفتوح الآن'), findsOneWidget);
      // Specialties tab is first.
      expect(find.text('الأطفال'), findsOneWidget);
      expect(find.text('الباطنة'), findsOneWidget);

      await tester.tap(find.text('Insurance'));
      await tester.pumpAndSettle();
      expect(find.text('ميد نت'), findsOneWidget);

      await tester.tap(find.text('About'));
      await tester.pumpAndSettle();
      expect(
        find.text('مركز طبي يضم عيادات الباطنة والأطفال.'),
        findsOneWidget,
      );
      expect(find.text('٩ ص - ٩ م'), findsOneWidget);
      expect(find.text('Closed'), findsOneWidget);
      expect(find.text('تختلف مواعيد العيادات حسب التخصص.'), findsOneWidget);
      expect(find.text('صيدلية'), findsOneWidget);
    });

    testWidgets('list screen shows count, cards, and sends the specialty', (
      tester,
    ) async {
      // The test font is much wider than the app font; keep the filter pill
      // (with its active-filters badge) inside its box.
      tester.platformDispatcher.textScaleFactorTestValue = 0.7;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final repo = FakeRepository();
      await pumpScreen(
        tester,
        MedicalCentersListScreen(
          specialtyId: 's1',
          specialtyName: 'طب الأطفال',
          repository: repo,
        ),
      );
      expect(find.text('طب الأطفال'), findsOneWidget);
      expect(find.text('2 centers'), findsOneWidget);
      expect(find.text('مركز الرعاية الطبي'), findsNWidgets(2));
      expect(repo.listQueries.first.toMap()['specialtyId'], 's1');
      expect(repo.listQueries.first.toMap()['sortBy'], 'Nearest');
    });

    testWidgets('list screen shows the empty state', (tester) async {
      final repo = FakeRepository()
        ..onList = () async => listResponse([], totalCount: 0);
      await pumpScreen(tester, MedicalCentersListScreen(repository: repo));
      expect(find.text('No medical centers'), findsOneWidget);
    });

    testWidgets('details screen shows the error state', (tester) async {
      final repo = FakeRepository()
        ..onProfile = () async => throw apiError('not found');
      await pumpScreen(
        tester,
        MedicalCenterDetailsScreen(id: centerId, repository: repo),
      );
      expect(find.text('not found'), findsOneWidget);
    });

    testWidgets('details favorite button toggles the heart', (tester) async {
      await pumpScreen(
        tester,
        MedicalCenterDetailsScreen(id: centerId, repository: FakeRepository()),
      );
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });
}
