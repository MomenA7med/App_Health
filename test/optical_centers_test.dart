import 'dart:convert';
import 'dart:io';

import 'package:app_health/apis/errors/error_api_model.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/core/data/models/meta/paging_send_model.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_filter_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_service_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_centers_response_model.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_center_profile_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_centers_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/toggle_optical_center_favorite_use_case.dart';
import 'package:app_health/features/optical_centers/presentation/bloc/optical_center_details_bloc.dart';
import 'package:app_health/features/optical_centers/presentation/bloc/optical_centers_bloc.dart';
import 'package:app_health/features/optical_centers/presentation/screens/optical_center_details_screen.dart';
import 'package:app_health/features/optical_centers/presentation/screens/optical_centers_list_screen.dart';
import 'package:app_health/utils/locale/app_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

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
  'servicesCount': 12,
  'servicesCountLabel': '١٢ تخصصًا',
  'isFavorite': favorite,
};

OpticalCentersResponseModel listResponse(
  List<Map<String, dynamic>> items, {
  int totalCount = 0,
  int page = 1,
}) => OpticalCentersResponseModel.fromJson({
  'success': true,
  'data': {
    'items': items,
    'page': page,
    'pageSize': 10,
    'totalCount': totalCount == 0 ? items.length : totalCount,
  },
});

OpticalCenterProfileModel profileModel({bool favorite = false}) =>
    OpticalCenterProfileModel.fromJson({
      'success': true,
      'data': {
        'header': centerJson(centerId, favorite: favorite),
        'services': [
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
          'scheduleNote': 'تختلف مواعيد العيادات حسب التخصص.',
          'facilitiesAndServices': ['مواقف سيارات', 'صيدلية'],
        },
        'insurance': {
          'companies': [
            {'id': 'i1', 'name': 'ميد نت', 'logoUrl': null},
          ],
        },
      },
    });

class FakeRepository implements BaseOpticalCentersRepository {
  Future<OpticalCentersResponseModel> Function() onList = () async =>
      listResponse([centerJson('c1'), centerJson('c2')], totalCount: 2);
  Future<OpticalCenterProfileModel> Function() onProfile = () async =>
      profileModel();
  Future<OpticalCenterFavoriteResponseModel> Function(String id) onFavorite =
      (id) async => OpticalCenterFavoriteResponseModel(
        opticalCenterId: id,
        isFavorite: true,
      );
  Future<OpticalCenterServicesResponseModel> Function(String? search)
  onServices = (_) async => const OpticalCenterServicesResponseModel(
    data: [OpticalCenterServiceModel(id: 's1', name: 'طب الأطفال')],
  );

  final List<OpticalCenterListSendModel> listQueries = [];
  final List<String?> serviceSearches = [];

  @override
  Future<OpticalCentersResponseModel> getOpticalCentersApi(
    OpticalCenterListSendModel sendModel,
  ) {
    listQueries.add(sendModel);
    return onList();
  }

  @override
  Future<OpticalCenterProfileModel> getProfileApi(String id) => onProfile();

  @override
  Future<OpticalCenterFavoriteResponseModel> toggleFavoriteApi(String id) =>
      onFavorite(id);

  @override
  Future<OpticalCenterServicesResponseModel> getServicesApi(String? search) {
    serviceSearches.add(search);
    return onServices(search);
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
      expect(model.servicesCountLabel, '١٢ تخصصًا');
      expect(model.isFavorite, isTrue);
      expect(model.locationLine, 'مدينة نصر، القاهرة');
      expect(model.copyWith(isFavorite: false).isFavorite, isFalse);
    });

    test('list response keeps paging and tolerates missing data', () {
      final model = listResponse([centerJson('c1')], totalCount: 25, page: 2);
      expect(model.page, 2);
      expect(model.totalCount, 25);
      final empty = OpticalCentersResponseModel.fromJson({'success': true});
      expect(empty.items, isEmpty);
      expect(empty.page, 1);
    });

    test('services response flags the "all" item', () {
      final model = OpticalCenterServicesResponseModel.fromJson({
        'data': [
          {'id': 'x', 'name': 'الكل', 'nameEn': 'All'},
          {'id': 's1', 'name': 'الأسنان', 'iconUrl': 'https://x/y.svg'},
        ],
      });
      expect(model.data.first.localizedName('en'), 'All');
      expect(model.data.first.localizedName('ar'), 'الكل');
      expect(model.data.last.iconUrl, 'https://x/y.svg');
    });

    test('profile parses services, about and insurance', () {
      final profile = profileModel();
      expect(profile.header.id, centerId);
      expect(profile.services.map((e) => e.name), ['الأطفال', 'الباطنة']);
      expect(profile.workingHours.last.isClosed, isTrue);
      expect(profile.workingHoursNote, isNotEmpty);
      expect(profile.facilitiesAndServices, ['مواقف سيارات', 'صيدلية']);
      expect(profile.insuranceCompanies.single.name, 'ميد نت');
    });

    test('send model only sends the filled query parameters', () {
      final send = OpticalCenterListSendModel(
        pagination: PagingListSendModel(pageNumber: 1, pageSize: 10),
      );
      expect(send.toMap(), {'page': 1, 'pageSize': 10});

      send
        ..pagination.searchText = 'نور'
        ..sortBy = HospitalSortOption.nearest.opticalCenterApiValue
        ..serviceId = 's1'
        ..governorateId = 'g1'
        ..areaId = ''
        ..insuranceCompanyId = 'i1'
        ..locationStrategy = 1;
      expect(send.toMap(), {
        'page': 1,
        'pageSize': 10,
        'search': 'نور',
        'sortBy': 'Nearest',
        'serviceId': 's1',
        'governorateId': 'g1',
        'insuranceCompanyId': 'i1',
        'locationStrategy': 1,
      });
      expect(
        HospitalSortOption.highestRated.opticalCenterApiValue,
        'HighestRating',
      );
    });

    test('filter counts active filters and can be cleared', () {
      expect(OpticalCenterFilterModel.initial.hasActiveFilters, isFalse);
      const filter = OpticalCenterFilterModel(
        governorate: 'القاهرة',
        governorateId: 'g1',
        serviceId: 's1',
        insuranceCompanyId: 'i1',
      );
      expect(filter.activeFiltersCount, 3);
      final cleared = filter.copyWith(
        clearGovernorate: true,
        clearService: true,
        clearInsurance: true,
      );
      expect(cleared.hasActiveFilters, isFalse);
    });
  });

  group('OpticalCentersBloc', () {
    late FakeRepository repo;
    late OpticalCentersBloc bloc;

    OpticalCenterListSendModel query(int page) => OpticalCenterListSendModel(
      pagination: PagingListSendModel(pageNumber: page, pageSize: 10),
    );

    setUp(() {
      repo = FakeRepository();
      bloc = OpticalCentersBloc(
        getOpticalCentersUseCase: GetOpticalCentersUseCase(repo),
        toggleFavoriteUseCase: ToggleOpticalCenterFavoriteUseCase(repo),
      );
    });

    tearDown(() => bloc.close());

    test('first page emits loading then loaded with meta', () async {
      final states = <OpticalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetOpticalCentersEvent(sendModel: query(1)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(states.first, isA<OpticalCentersLoadingState>());
      final loaded = states.last as OpticalCentersLoadedState;
      expect(loaded.response.items, hasLength(2));
      expect(loaded.response.metaUiModel.total, 2);
      expect(loaded.response.metaUiModel.hasNext, isFalse);
    });

    test('next pages emit the paging loading state', () async {
      final states = <OpticalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetOpticalCentersEvent(sendModel: query(2)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(states.first, isA<OpticalCentersPagingLoadingState>());
    });

    test('failure emits the server message', () async {
      repo.onList = () async => throw apiError('boom');
      final states = <OpticalCentersState>[];
      final sub = bloc.stream.listen(states.add);
      bloc.add(GetOpticalCentersEvent(sendModel: query(1)));
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect((states.last as OpticalCentersErrorState).message, 'boom');
    });

    test('favorite toggle stores the value confirmed by the server', () async {
      expect(bloc.isFavorite('c1', false), isFalse);
      bloc.add(ToggleOpticalCenterFavoriteEvent('c1'));
      final state = await bloc.stream.firstWhere(
        (s) => s is OpticalCenterFavoriteChangedState,
      );
      expect((state as OpticalCenterFavoriteChangedState).isFavorite, isTrue);
      expect(bloc.isFavorite('c1', false), isTrue);
    });

    test('favorite failure keeps the previous value and reports it', () async {
      repo.onFavorite = (_) async => throw apiError('no auth');
      bloc.add(ToggleOpticalCenterFavoriteEvent('c1'));
      final state = await bloc.stream.firstWhere(
        (s) => s is OpticalCenterFavoriteErrorState,
      );
      expect((state as OpticalCenterFavoriteErrorState).message, 'no auth');
      expect(bloc.isFavorite('c1', false), isFalse);
    });
  });

  group('OpticalCenterDetailsBloc', () {
    late FakeRepository repo;
    late OpticalCenterDetailsBloc bloc;

    setUp(() {
      repo = FakeRepository();
      bloc = OpticalCenterDetailsBloc(
        getProfileUseCase: GetOpticalCenterProfileUseCase(repo),
        toggleFavoriteUseCase: ToggleOpticalCenterFavoriteUseCase(repo),
      );
    });

    tearDown(() => bloc.close());

    test('fetch loads the profile and tabs can change', () async {
      bloc.add(const FetchOpticalCenterDetailsEvent(centerId));
      final loaded =
          await bloc.stream.firstWhere(
                (s) => s is OpticalCenterDetailsLoadedState,
              )
              as OpticalCenterDetailsLoadedState;
      expect(loaded.profile.header.id, centerId);
      expect(loaded.activeTab, 0);

      bloc.add(const ChangeOpticalCenterTabEvent(2));
      final changed =
          await bloc.stream.firstWhere(
                (s) => s is OpticalCenterDetailsLoadedState && s.activeTab == 2,
              )
              as OpticalCenterDetailsLoadedState;
      expect(changed.activeTab, 2);
    });

    test('fetch failure emits the error state', () async {
      repo.onProfile = () async => throw apiError('not found');
      bloc.add(const FetchOpticalCenterDetailsEvent(centerId));
      final state =
          await bloc.stream.firstWhere(
                (s) => s is OpticalCenterDetailsErrorState,
              )
              as OpticalCenterDetailsErrorState;
      expect(state.message, 'not found');
    });

    test(
      'favorite toggle uses the server value, failure reports once',
      () async {
        bloc.add(const FetchOpticalCenterDetailsEvent(centerId));
        await bloc.stream.firstWhere(
          (s) => s is OpticalCenterDetailsLoadedState,
        );

        bloc.add(const ToggleOpticalCenterDetailsFavoriteEvent());
        final on =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is OpticalCenterDetailsLoadedState &&
                      !s.isToggling &&
                      s.isFavorite,
                )
                as OpticalCenterDetailsLoadedState;
        expect(on.favoriteError, isNull);

        repo.onFavorite = (_) async => throw apiError('offline');
        bloc.add(const ToggleOpticalCenterDetailsFavoriteEvent());
        final failed =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is OpticalCenterDetailsLoadedState &&
                      s.favoriteError != null,
                )
                as OpticalCenterDetailsLoadedState;
        expect(failed.favoriteError, 'offline');
        expect(failed.isFavorite, isTrue);
      },
    );
  });

  group('screens', () {
    testWidgets('details screen shows header and the three tabs', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        OpticalCenterDetailsScreen(id: centerId, repository: FakeRepository()),
      );

      expect(find.text('مركز الرعاية الطبي'), findsOneWidget);
      expect(find.text('Accepts insurance'), findsOneWidget);
      expect(find.text('مفتوح الآن'), findsOneWidget);
      // Services tab is first.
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

    testWidgets(
      'list screen shows count, cards, and starts from the list directly',
      (tester) async {
        // The test font is much wider than the app font; keep the filter pill
        // (with its active-filters badge) inside its box.
        tester.platformDispatcher.textScaleFactorTestValue = 0.7;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final repo = FakeRepository();
        await pumpScreen(tester, OpticalCentersListScreen(repository: repo));
        expect(find.text('Optical Centers'), findsOneWidget);
        expect(find.text('2 centers'), findsOneWidget);
        expect(find.text('مركز الرعاية الطبي'), findsNWidgets(2));
        expect(
          repo.listQueries.first.toMap().containsKey('serviceId'),
          isFalse,
        );
        expect(repo.listQueries.first.toMap()['sortBy'], 'Nearest');
      },
    );

    testWidgets('list screen shows the empty state', (tester) async {
      final repo = FakeRepository()
        ..onList = () async => listResponse([], totalCount: 0);
      await pumpScreen(tester, OpticalCentersListScreen(repository: repo));
      expect(find.text('No optical centers'), findsOneWidget);
    });

    testWidgets('details screen shows the error state', (tester) async {
      final repo = FakeRepository()
        ..onProfile = () async => throw apiError('not found');
      await pumpScreen(
        tester,
        OpticalCenterDetailsScreen(id: centerId, repository: repo),
      );
      expect(find.text('not found'), findsOneWidget);
    });

    testWidgets('details favorite button toggles the heart', (tester) async {
      await pumpScreen(
        tester,
        OpticalCenterDetailsScreen(id: centerId, repository: FakeRepository()),
      );
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
      await tester.tap(find.byIcon(Icons.favorite_border_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    });
  });
}
