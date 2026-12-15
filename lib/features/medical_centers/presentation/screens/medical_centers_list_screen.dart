import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/pagination_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/addresses/presentation/widgets/choose_address_bottom_sheet.dart';
import 'package:app_health/features/core/data/models/meta/paging_send_model.dart';
import 'package:app_health/features/core/domain/entities/meta/meta_ui_model.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_filter_sort_row_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_sort_bottom_sheet_widget.dart';
import 'package:app_health/features/medical_centers/data/datasources/medical_centers_api_manager.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_filter_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_list_send_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';
import 'package:app_health/features/medical_centers/data/repository/medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_centers_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/toggle_medical_center_favorite_use_case.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_centers_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_center_details_screen.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_centers_filter_screen.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_card_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/features/widgets/pagination_widgets/paging_swipe_to_refresh_list_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class MedicalCentersListScreen extends StatelessWidget {
  final String? specialtyId;
  final String? specialtyName;
  final BaseMedicalCentersRepository? repository;

  const MedicalCentersListScreen({
    super.key,
    this.specialtyId,
    this.specialtyName,
    this.repository,
  });

  static const String routeName = '/medical-centers-list';

  static void open({
    required BuildContext context,
    String? specialtyId,
    String? specialtyName,
  }) {
    context.push(
      routeName,
      extra: {'specialtyId': specialtyId, 'specialtyName': specialtyName},
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo =
        repository ??
        MedicalCentersRepository(
          MedicalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    return BlocProvider<MedicalCentersBloc>(
      create: (_) => MedicalCentersBloc(
        getMedicalCentersUseCase: GetMedicalCentersUseCase(repo),
        toggleFavoriteUseCase: ToggleMedicalCenterFavoriteUseCase(repo),
      ),
      child: _MedicalCentersListBody(
        specialtyId: specialtyId,
        specialtyName: specialtyName,
        repository: repo,
      ),
    );
  }
}

class _MedicalCentersListBody extends BaseStatefulScreenWidget {
  final String? specialtyId;
  final String? specialtyName;
  final BaseMedicalCentersRepository repository;

  const _MedicalCentersListBody({
    required this.specialtyId,
    required this.specialtyName,
    required this.repository,
  });

  @override
  BaseScreenState<_MedicalCentersListBody> baseScreenCreateState() =>
      _MedicalCentersListBodyState();
}

class _MedicalCentersListBodyState
    extends BaseScreenState<_MedicalCentersListBody>
    with PaginationManager<MedicalCenterModel> {
  late MedicalCenterListSendModel sendModel;
  final TextEditingController _searchController = TextEditingController();
  HospitalSortOption _currentSort = HospitalSortOption.nearest;
  late MedicalCenterFilterModel _currentFilter;
  MetaUiModel _metaUiModel = MetaUiModel.emptyOne();
  bool _empty = false;
  int _count = 0;

  @override
  void initState() {
    _currentFilter = MedicalCenterFilterModel(
      specialtyId: widget.specialtyId,
      specialty: widget.specialtyName,
    );
    sendModel = MedicalCenterListSendModel(
      pagination: PagingListSendModel(pageSize: 10),
      sortBy: _currentSort.medicalCenterApiValue,
      specialtyId: widget.specialtyId,
    );
    Future.microtask(_load);
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  MedicalCentersBloc get _bloc => BlocProvider.of<MedicalCentersBloc>(context);

  void _load() {
    sendModel.pagination.pageNumber++;
    _bloc.add(GetMedicalCentersEvent(sendModel: sendModel));
  }

  void _resetPaging() {
    sendModel.pagination = PagingListSendModel(
      pageSize: 10,
      searchText: sendModel.pagination.searchText,
    );
    resetPagination();
  }

  @override
  lastPageCallback() {
    _bloc.add(NoMoreMedicalCentersEvent());
  }

  static String? _nullIfEmpty(String? v) => (v == null || v.isEmpty) ? null : v;

  void _applyFilter(MedicalCenterFilterModel filter) {
    setState(() => _currentFilter = filter);
    sendModel.specialtyId = _nullIfEmpty(filter.specialtyId);
    sendModel.governorateId = _nullIfEmpty(filter.governorateId);
    sendModel.areaId = _nullIfEmpty(filter.areaId);
    sendModel.insuranceCompanyId = _nullIfEmpty(filter.insuranceCompanyId);
    sendModel.locationStrategy = filter.locationMode == 'saved' ? 1 : 0;
    _resetPaging();
    _load();
  }

  void _applySort(HospitalSortOption sort) {
    setState(() => _currentSort = sort);
    sendModel.sortBy = sort.medicalCenterApiValue;
    _resetPaging();
    _load();
  }

  void _onSearch(String value) {
    _resetPaging();
    sendModel.pagination.searchText = value;
    _load();
  }

  void _reload() {
    _resetPaging();
    _load();
  }

  String _sortLabel(BuildContext context) => context.translate(
    _currentSort == HospitalSortOption.nearest
        ? LocalizationKeys.nearestToYou
        : LocalizationKeys.highestRated,
  );

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 44.h,
      child: Row(
        children: [
          Expanded(
            child: Text(
              (widget.specialtyName != null && widget.specialtyName!.isNotEmpty)
                  ? widget.specialtyName!
                  : context.translate(LocalizationKeys.medicalCenters),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 28.sp,
                height: 44 / 28,
                fontWeight: FontWeight.bold,
                color: AppColors.hospitalTextPrimary,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Container(
            height: 32.h,
            constraints: BoxConstraints(minWidth: 100.w),
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context
                  .translate(LocalizationKeys.medicalCentersCount)
                  .replaceAll('{count}', '$_count'),
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.emergencyBadgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        showLocation: true,
        onLocationTap: () => ChooseAddressBottomSheet.show(context: context),
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<MedicalCentersBloc, MedicalCentersState>(
          listener: (context, state) {
            if (state is MedicalCentersErrorState) {
              stopPaginationLoading();
              showFeedbackMessage(
                state.isLocalizationKey
                    ? context.translate(state.message)
                    : state.message,
              );
            } else if (state is MedicalCenterFavoriteErrorState) {
              showFeedbackMessage(
                state.isLocalizationKey
                    ? context.translate(state.message)
                    : state.message,
              );
            } else if (state is MedicalCentersLoadedState) {
              _metaUiModel = state.response.metaUiModel;
              _count = _metaUiModel.total;
              stopPaginationLoading();
              alignPaginationWithApi(
                _metaUiModel.hasPrevious,
                _metaUiModel.hasNext,
                state.response.items,
              );
              _empty = getUpdatedData.isEmpty;
            }
          },
          builder: (context, state) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),
                  _buildHeader(context),
                  SizedBox(height: 12.h),
                  HospitalSearchBarWidget(
                    controller: _searchController,
                    hintText: context.translate(
                      LocalizationKeys.searchMedicalCenters,
                    ),
                    onChanged: _onSearch,
                  ),
                  SizedBox(height: 12.h),
                  HospitalFilterSortRowWidget(
                    onFilterTap: () async {
                      final result = await MedicalCentersFilterScreen.open(
                        context: context,
                        currentFilter: _currentFilter,
                        repository: widget.repository,
                      );
                      if (result != null) _applyFilter(result);
                    },
                    onSortTap: () => HospitalSortBottomSheetWidget.show(
                      context: context,
                      currentSort: _currentSort,
                      onApply: _applySort,
                      title: context.translate(
                        LocalizationKeys.sortMedicalCenters,
                      ),
                    ),
                    sortLabel: _sortLabel(context),
                    hasActiveFilter: _currentFilter.hasActiveFilters,
                    activeFiltersCount: _currentFilter.activeFiltersCount,
                  ),
                  SizedBox(height: 16.h),
                  Expanded(child: _buildContent(context, state)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, MedicalCentersState state) {
    if (state is MedicalCentersLoadingState) {
      return const Center(child: LoaderWidget());
    }
    if (state is MedicalCentersErrorState && getUpdatedData.isEmpty) {
      return AppErrorWidget(
        errorMessage: state.message,
        isLocalizationKey: state.isLocalizationKey,
        onRetry: _reload,
      );
    }
    if (_empty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.apartment_rounded,
              size: 64.r,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 16.h),
            Text(
              context.translate(LocalizationKeys.noMedicalCentersFound),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonBlackTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.translate(LocalizationKeys.noMedicalCentersDesc),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
            ),
            if (_currentFilter.hasActiveFilters ||
                _searchController.text.isNotEmpty) ...[
              SizedBox(height: 12.h),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  sendModel.pagination.searchText = '';
                  _applyFilter(MedicalCenterFilterModel.initial);
                },
                child: Text(
                  context.translate(LocalizationKeys.clearAll),
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.colorPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return PagingSwipeToRefreshListWidget(
      reachedEndOfScroll: () {
        if (shouldLoadMore) {
          startPaginationLoading();
          _load();
        } else if (shouldShowNoMoreData) {
          lastPageCallback();
        }
      },
      listPadding: EdgeInsets.only(bottom: 24.h),
      itemClickable: false,
      itemWidget: (int index) {
        final center = getUpdatedData[index];
        return MedicalCenterCardWidget(
          center: center,
          isFavorite: _bloc.isFavorite(center.id, center.isFavorite),
          onFavoriteTap: () =>
              _bloc.add(ToggleMedicalCenterFavoriteEvent(center.id)),
          onTap: () => MedicalCenterDetailsScreen.open(context, id: center.id),
        );
      },
      swipedToRefresh: _reload,
      listLength: getUpdatedData.length,
      showPagingLoader: currentLoadingState,
    );
  }
}
