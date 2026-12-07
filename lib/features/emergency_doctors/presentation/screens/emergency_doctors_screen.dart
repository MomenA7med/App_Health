import 'package:app_health/features/doctor_details/presentation/screens/doctor_details_screen.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/pagination_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/domain/entities/meta/meta_ui_model.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/emergency_call/presentation/screens/emergency_call_screen.dart';
import 'package:app_health/features/emergency_doctors/data/datasources/emergency_doctors_api_manager.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctor_filter_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_send_model.dart';
import 'package:app_health/features/emergency_doctors/data/repository/emergency_doctors_repository.dart';
import 'package:app_health/features/emergency_doctors/domain/repositories/base_emergency_doctors_repository.dart';
import 'package:app_health/features/emergency_doctors/domain/usecases/get_emergency_doctors_use_case.dart';
import 'package:app_health/features/emergency_doctors/presentation/bloc/emergency_doctors_bloc.dart';
import 'package:app_health/features/emergency_doctors/presentation/screens/emergency_doctors_filter_screen.dart';
import 'package:app_health/features/emergency_doctors/presentation/widgets/emergency_doctor_card_widget.dart';
import 'package:app_health/features/emergency_doctors/presentation/widgets/emergency_doctor_sort_bottom_sheet_widget.dart';
import 'package:app_health/features/emergency_doctors/presentation/widgets/emergency_doctors_section_widgets.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/features/widgets/filter_and_sort_row_widget.dart';
import 'package:app_health/features/widgets/pagination_widgets/paging_swipe_to_refresh_list_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class EmergencyDoctorsScreen extends StatelessWidget {
  final String specialtyId;
  final String specialtyName;
  final BaseEmergencyDoctorsRepository? repository;

  const EmergencyDoctorsScreen({
    super.key,
    required this.specialtyId,
    required this.specialtyName,
    this.repository,
  });

  static const String routeName = '/emergency-doctors';

  static void open({
    required BuildContext context,
    required String specialtyId,
    required String specialtyName,
  }) {
    context.push(
      routeName,
      extra: {'specialtyId': specialtyId, 'specialtyName': specialtyName},
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EmergencyDoctorsBloc>(
      create: (_) => EmergencyDoctorsBloc(
        getEmergencyDoctorsUseCase: GetEmergencyDoctorsUseCase(
          repository ??
              EmergencyDoctorsRepository(
                EmergencyDoctorsApiManager(GetIt.I<DioApiManager>()),
              ),
        ),
      ),
      child: _EmergencyDoctorsView(
        specialtyId: specialtyId,
        specialtyName: specialtyName,
      ),
    );
  }
}

class _EmergencyDoctorsView extends BaseStatefulScreenWidget {
  final String specialtyId;
  final String specialtyName;

  const _EmergencyDoctorsView({
    required this.specialtyId,
    required this.specialtyName,
  });

  @override
  BaseScreenState<_EmergencyDoctorsView> baseScreenCreateState() =>
      _EmergencyDoctorsViewState();
}

class _EmergencyDoctorsViewState extends BaseScreenState<_EmergencyDoctorsView>
    with PaginationManager<EmergencyDoctorModel> {
  EmergencyDoctorFilterModel _filter = const EmergencyDoctorFilterModel();
  EmergencyDoctorSort _sort = EmergencyDoctorSort.suggested;
  MetaUiModel _meta = MetaUiModel.emptyOne();
  int _page = 1;

  EmergencyDoctorsBloc get _bloc => context.read<EmergencyDoctorsBloc>();

  String get _specialtyId => _filter.specialty?.id ?? widget.specialtyId;

  String get _specialtyName =>
      _filter.specialty?.getName(context) ?? widget.specialtyName;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  void _fetch() {
    _bloc.add(
      GetEmergencyDoctorsEvent(
        EmergencyDoctorsSendModel(
          specialtyId: _specialtyId,
          gender: _filter.gender,
          minimumRating: _filter.minimumRating,
          sortBy: _sort,
          page: _page,
        ),
      ),
    );
  }

  void _reload() {
    _page = 1;
    _meta = MetaUiModel.emptyOne();
    stopPaginationLoading();
    resetPagination();
    _fetch();
  }

  void _loadNextPage() {
    if (!shouldLoadMore) return;
    startPaginationLoading();
    _page++;
    _fetch();
  }

  void _applyFilter(EmergencyDoctorFilterModel filter) {
    setState(() => _filter = filter);
    _reload();
  }

  void _applySort(EmergencyDoctorSort sort) {
    _sort = sort;
    _reload();
  }

  void _onStateChanged(BuildContext context, EmergencyDoctorsState state) {
    if (state is EmergencyDoctorsLoadedState) {
      final response = state.response;
      _meta = MetaUiModel.fromMetaApiModel(response.metaApiModel);
      stopPaginationLoading();

      // Suggestions can repeat across pages.
      final Set<String> knownIds = {
        if (_meta.hasPrevious)
          for (final doctor in getUpdatedData) doctor.id,
      };
      alignPaginationWithApi(_meta.hasPrevious, _meta.hasNext, [
        for (final doctor in [...response.items, ...response.suggestions])
          if (knownIds.add(doctor.id)) doctor,
      ]);
    } else if (state is EmergencyDoctorsErrorState) {
      stopPaginationLoading();
      // Retry the failed page on the next scroll instead of skipping it.
      if (_page > 1) _page--;
      showFeedbackMessage(
        state.isLocalizationKey
            ? context.translate(state.errorMessage)
            : state.errorMessage,
      );
    }
  }

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        screenTitle: context
            .translate(LocalizationKeys.emergencyDoctorsTitle)
            .replaceAll('{specialty}', _specialtyName),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: BlocConsumer<EmergencyDoctorsBloc, EmergencyDoctorsState>(
            listener: _onStateChanged,
            builder: (context, state) {
              final bool isLoading =
                  state is EmergencyDoctorsInitialState ||
                  state is EmergencyDoctorsLoadingState;
              final bool hasError =
                  state is EmergencyDoctorsErrorState && getUpdatedData.isEmpty;
              // The design hides filter and sort when nothing can be listed.
              final bool showControls =
                  getUpdatedData.isNotEmpty ||
                  _filter.hasActiveFilters ||
                  isLoading;

              return Column(
                children: [
                  if (showControls) ...[
                    SizedBox(height: 12.h),
                    _buildFilterAndSortRow(context),
                    SizedBox(height: 16.h),
                  ],
                  Expanded(
                    child: isLoading
                        ? const Center(child: LoaderWidget())
                        : hasError
                        ? AppErrorWidget(
                            errorMessage: state.errorMessage,
                            isLocalizationKey: state.isLocalizationKey,
                            onRetry: _reload,
                          )
                        : _buildList(context),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterAndSortRow(BuildContext context) {
    return FilterAndSortRowWidget(
      onFilterTap: () {
        EmergencyDoctorsFilterScreen.open(
          context: context,
          currentFilter: _filter,
          onApply: _applyFilter,
        );
      },
      onSortTap: () {
        EmergencyDoctorSortBottomSheetWidget.show(
          context: context,
          currentSort: _sort,
          onApply: _applySort,
        );
      },
      sortLabel: context.translate(LocalizationKeys.sort),
      hasActiveFilter: _filter.hasActiveFilters,
      activeFiltersCount: _filter.activeFiltersCount,
    );
  }

  List<Widget> _buildRows(BuildContext context) {
    if (getUpdatedData.isEmpty) {
      return [
        NoEmergencyDoctorsWidget(
          specialtyName: _specialtyName,
          onChooseAnotherSpecialty: () => context.pop(),
          onClearFilters: _filter.hasActiveFilters
              ? () => _applyFilter(const EmergencyDoctorFilterModel())
              : null,
        ),
      ];
    }

    bool isGeneral(EmergencyDoctorModel doctor) =>
        doctor.isGeneralPractitioner && doctor.specialtyId != _specialtyId;
    final specialists = getUpdatedData.where((d) => !isGeneral(d)).toList();
    final generals = getUpdatedData.where(isGeneral).toList();
    // Later pages may still contain specialists.
    final bool noSpecialist = specialists.isEmpty && !_meta.hasNext;

    Widget card(EmergencyDoctorModel doctor) => EmergencyDoctorCardWidget(
      key: ValueKey(doctor.id),
      doctor: doctor,
      isFavorite: _bloc.isFavorite(doctor),
      onFavoriteTap: () =>
          _bloc.add(ToggleEmergencyDoctorFavoriteEvent(doctor)),
      onCallTap: () =>
          EmergencyCallScreen.open(context: context, doctor: doctor),
      onTap: () => DoctorDetailsScreen.open(
        context,
        doctorId: doctor.id,
        emergencyDoctor: doctor,
      ),
    );

    return [
      if (noSpecialist) NoSpecialistBannerWidget(specialtyName: _specialtyName),
      if (specialists.isNotEmpty) ...[
        EmergencySectionHeaderWidget(
          title: context
              .translate(LocalizationKeys.specialtyDoctorsTitle)
              .replaceAll('{specialty}', _specialtyName),
          count: specialists.length,
        ),
        ...specialists.map(card),
      ],
      if (generals.isNotEmpty) ...[
        EmergencySectionHeaderWidget(
          title: context.translate(LocalizationKeys.generalDoctorsTitle),
          count: generals.length,
          subtitle: noSpecialist
              ? null
              : context.translate(LocalizationKeys.generalDoctorsSubtitle),
        ),
        ...generals.map(card),
      ],
      if (noSpecialist)
        ChooseAnotherSpecialtyButton(onTap: () => context.pop()),
    ];
  }

  Widget _buildList(BuildContext context) {
    final List<Widget> rows = _buildRows(context);
    return PagingSwipeToRefreshListWidget(
      reachedEndOfScroll: _loadNextPage,
      swipedToRefresh: _reload,
      itemWidget: (index) => rows[index],
      listLength: rows.length,
      showPagingLoader: currentLoadingState,
      itemClickable: false,
      listPadding: EdgeInsets.only(bottom: 24.h),
    );
  }
}
