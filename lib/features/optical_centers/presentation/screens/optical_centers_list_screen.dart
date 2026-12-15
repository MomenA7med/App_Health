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
import 'package:app_health/features/optical_centers/data/datasources/optical_centers_api_manager.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_filter_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_list_send_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_model.dart';
import 'package:app_health/features/optical_centers/data/repository/optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_centers_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/toggle_optical_center_favorite_use_case.dart';
import 'package:app_health/features/optical_centers/presentation/bloc/optical_centers_bloc.dart';
import 'package:app_health/features/optical_centers/presentation/screens/optical_center_details_screen.dart';
import 'package:app_health/features/optical_centers/presentation/screens/optical_centers_filter_screen.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_card_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/features/widgets/pagination_widgets/paging_swipe_to_refresh_list_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class OpticalCentersListScreen extends StatelessWidget {
  final BaseOpticalCentersRepository? repository;

  const OpticalCentersListScreen({super.key, this.repository});

  static const String routeName = '/optical-centers-list';

  static void open({required BuildContext context}) {
    context.push(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final repo =
        repository ??
        OpticalCentersRepository(
          OpticalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    return BlocProvider<OpticalCentersBloc>(
      create: (_) => OpticalCentersBloc(
        getOpticalCentersUseCase: GetOpticalCentersUseCase(repo),
        toggleFavoriteUseCase: ToggleOpticalCenterFavoriteUseCase(repo),
      ),
      child: _OpticalCentersListBody(repository: repo),
    );
  }
}

class _OpticalCentersListBody extends BaseStatefulScreenWidget {
  final BaseOpticalCentersRepository repository;

  const _OpticalCentersListBody({required this.repository});

  @override
  BaseScreenState<_OpticalCentersListBody> baseScreenCreateState() =>
      _OpticalCentersListBodyState();
}

class _OpticalCentersListBodyState
    extends BaseScreenState<_OpticalCentersListBody>
    with PaginationManager<OpticalCenterModel> {
  late OpticalCenterListSendModel sendModel;
  final TextEditingController _searchController = TextEditingController();
  HospitalSortOption _currentSort = HospitalSortOption.nearest;
  late OpticalCenterFilterModel _currentFilter;
  MetaUiModel _metaUiModel = MetaUiModel.emptyOne();
  bool _empty = false;
  int _count = 0;

  @override
  void initState() {
    _currentFilter = OpticalCenterFilterModel.initial;
    sendModel = OpticalCenterListSendModel(
      pagination: PagingListSendModel(pageSize: 10),
      sortBy: _currentSort.opticalCenterApiValue,
    );
    Future.microtask(_load);
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  OpticalCentersBloc get _bloc => BlocProvider.of<OpticalCentersBloc>(context);

  void _load() {
    sendModel.pagination.pageNumber++;
    _bloc.add(GetOpticalCentersEvent(sendModel: sendModel));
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
    _bloc.add(NoMoreOpticalCentersEvent());
  }

  static String? _nullIfEmpty(String? v) => (v == null || v.isEmpty) ? null : v;

  void _applyFilter(OpticalCenterFilterModel filter) {
    setState(() => _currentFilter = filter);
    sendModel.serviceId = _nullIfEmpty(filter.serviceId);
    sendModel.governorateId = _nullIfEmpty(filter.governorateId);
    sendModel.areaId = _nullIfEmpty(filter.areaId);
    sendModel.insuranceCompanyId = _nullIfEmpty(filter.insuranceCompanyId);
    sendModel.locationStrategy = filter.locationMode == 'saved' ? 1 : 0;
    _resetPaging();
    _load();
  }

  void _applySort(HospitalSortOption sort) {
    setState(() => _currentSort = sort);
    sendModel.sortBy = sort.opticalCenterApiValue;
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
              context.translate(LocalizationKeys.opticalCenters),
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
                  .translate(LocalizationKeys.opticalCentersCount)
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
        child: BlocConsumer<OpticalCentersBloc, OpticalCentersState>(
          listener: (context, state) {
            if (state is OpticalCentersErrorState) {
              stopPaginationLoading();
              showFeedbackMessage(
                state.isLocalizationKey
                    ? context.translate(state.message)
                    : state.message,
              );
            } else if (state is OpticalCenterFavoriteErrorState) {
              showFeedbackMessage(
                state.isLocalizationKey
                    ? context.translate(state.message)
                    : state.message,
              );
            } else if (state is OpticalCentersLoadedState) {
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
                      LocalizationKeys.searchOpticalCenters,
                    ),
                    onChanged: _onSearch,
                  ),
                  SizedBox(height: 12.h),
                  HospitalFilterSortRowWidget(
                    onFilterTap: () async {
                      final result = await OpticalCentersFilterScreen.open(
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
                        LocalizationKeys.sortOpticalCenters,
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

  Widget _buildContent(BuildContext context, OpticalCentersState state) {
    if (state is OpticalCentersLoadingState) {
      return const Center(child: LoaderWidget());
    }
    if (state is OpticalCentersErrorState && getUpdatedData.isEmpty) {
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
              context.translate(LocalizationKeys.noOpticalCentersFound),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonBlackTextColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.translate(LocalizationKeys.noOpticalCentersDesc),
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
                  _applyFilter(OpticalCenterFilterModel.initial);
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
        return OpticalCenterCardWidget(
          center: center,
          isFavorite: _bloc.isFavorite(center.id, center.isFavorite),
          onFavoriteTap: () =>
              _bloc.add(ToggleOpticalCenterFavoriteEvent(center.id)),
          onTap: () => OpticalCenterDetailsScreen.open(context, id: center.id),
        );
      },
      swipedToRefresh: _reload,
      listLength: getUpdatedData.length,
      showPagingLoader: currentLoadingState,
    );
  }
}
