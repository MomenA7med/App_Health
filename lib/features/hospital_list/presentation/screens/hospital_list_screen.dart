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
import 'package:app_health/features/hospital_details/presentation/screens/hospital_details_screen.dart';
import 'package:app_health/features/hospital_list/data/datasources/hospital_list_api_manager.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_filter_model.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_list_send_model.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_model.dart';
import 'package:app_health/features/hospital_list/data/repository/hospital_list_repository.dart';
import 'package:app_health/features/hospital_list/domain/usecases/get_hospital_list_use_case.dart';
import 'package:app_health/features/hospital_list/presentation/bloc/hospital_list_bloc.dart';
import 'package:app_health/features/hospital_list/presentation/bloc/hospital_list_event.dart';
import 'package:app_health/features/hospital_list/presentation/bloc/hospital_list_state.dart';
import 'package:app_health/features/hospital_list/presentation/screens/hospital_list_filter_screen.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_card_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_filter_sort_row_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_sort_bottom_sheet_widget.dart';
import 'package:app_health/features/widgets/pagination_widgets/paging_swipe_to_refresh_list_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class HospitalListScreen extends StatelessWidget {
  const HospitalListScreen({super.key});

  static const String routeName = '/hospital-list';

  static void open({required BuildContext context}) {
    context.push(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final DioApiManager dioApiManager = GetIt.I<DioApiManager>();
    final HospitalListRepository repository = HospitalListRepository(
      HospitalListApiManager(dioApiManager),
    );
    final GetHospitalListsUseCase useCase = GetHospitalListsUseCase(repository);

    return BlocProvider<HospitalListsBloc>(
      create: (BuildContext context) =>
          HospitalListsBloc(getHospitalListsUseCase: useCase),
      child: const HospitalListScreenWithBloc(),
    );
  }
}

class HospitalListScreenWithBloc extends BaseStatefulScreenWidget {
  const HospitalListScreenWithBloc({super.key});

  @override
  BaseScreenState<HospitalListScreenWithBloc> baseScreenCreateState() =>
      _HospitalListScreenWithBlocState();
}

class _HospitalListScreenWithBlocState
    extends BaseScreenState<HospitalListScreenWithBloc>
    with PaginationManager<HospitalModel> {
  MetaUiModel _metaUiModel = MetaUiModel.emptyOne();
  late HospitalListSendModel sendModel;
  final TextEditingController _searchController = TextEditingController();
  HospitalSortOption currentSort = HospitalSortOption.highestRated;
  HospitalFilterModel currentFilter = HospitalFilterModel.initial;
  bool empty = false;
  int count = 0;

  @override
  void initState() {
    sendModel = HospitalListSendModel(
      pagination: PagingListSendModel(pageSize: 10),
    );
    Future.microtask(_getHospitalListsApiEvent);
    super.initState();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  HospitalListsBloc get currentBloc =>
      BlocProvider.of<HospitalListsBloc>(context);

  void _getHospitalListsApiEvent() {
    sendModel.pagination.pageNumber++;
    currentBloc.add(GetHospitalListsApiEvent(sendModel: sendModel));
  }

  void _resetPaging() {
    sendModel.pagination = PagingListSendModel(pageSize: 10);
    resetPagination();
  }

  @override
  lastPageCallback() {
    currentBloc.add(NoMoreDataToLoadEvent());
  }

  void _applyFilter(HospitalFilterModel filter) {
    setState(() {
      currentFilter = filter;
    });
    sendModel.governorateId =
        (filter.governorateId != null && filter.governorateId!.isNotEmpty)
        ? filter.governorateId
        : null;
    sendModel.areaId = (filter.areaId != null && filter.areaId!.isNotEmpty)
        ? filter.areaId
        : null;
    sendModel.specialtyId =
        (filter.specialtyId != null && filter.specialtyId!.isNotEmpty)
        ? filter.specialtyId
        : null;
    sendModel.insuranceCompanyId =
        (filter.insuranceCompanyId != null &&
            filter.insuranceCompanyId!.isNotEmpty)
        ? filter.insuranceCompanyId
        : null;
    _resetPaging();
    _getHospitalListsApiEvent();
  }

  void _applySort(HospitalSortOption sort) {
    setState(() {
      currentSort = sort;
    });
    sendModel.sortBy = sort.toString();
    _resetPaging();
    _getHospitalListsApiEvent();
  }

  void _textChanged(String value) {
    _resetPaging();
    sendModel.pagination.searchText = value;
    _getHospitalListsApiEvent();
  }

  String _getSortOptionLabel(BuildContext context, HospitalSortOption option) {
    switch (option) {
      case HospitalSortOption.nearest:
        return context.translate(LocalizationKeys.nearestToYou);
      case HospitalSortOption.highestRated:
        return context.translate(LocalizationKeys.highestRated);
    }
  }

  Widget _buildHeader(BuildContext context, int count) {
    return SizedBox(
      height: 44.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              context.translate(LocalizationKeys.hospitals),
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
                  .translate(LocalizationKeys.hospitalsCount)
                  .replaceAll('{count}', '$count'),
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

  Widget _buildFilterAndSortRow(BuildContext context) {
    return HospitalFilterSortRowWidget(
      onFilterTap: () async {
        final result = await HospitalListFilterScreen.open(
          context: context,
          currentFilter: currentFilter,
        );
        if (result != null) {
          _applyFilter(result);
        }
      },
      onSortTap: () {
        HospitalSortBottomSheetWidget.show(
          context: context,
          currentSort: currentSort,
          onApply: _applySort,
        );
      },
      sortLabel: _getSortOptionLabel(context, currentSort),
      hasActiveFilter: currentFilter.hasActiveFilters,
      activeFiltersCount: currentFilter.activeFiltersCount,
    );
  }

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        showLocation: true,
        onLocationTap: () async {
          await ChooseAddressBottomSheet.show(
            context: context,
            // onSelectAddress: (selected) {
            //   setState(() {
            //     sendModel.governorateId = selected.effectiveGovernorateId;
            //     sendModel.areaId = selected.effectiveAreaId;
            //   });
            //   _resetPaging();
            //   _getHospitalListsApiEvent();
            // },
            // onSelectCurrentLocation: () {
            //   setState(() {
            //     sendModel.governorateId = null;
            //     sendModel.areaId = null;
            //   });
            //   _resetPaging();
            //   _getHospitalListsApiEvent();
            // },
          );
        },
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<HospitalListsBloc, HospitalListsState>(
          listener: (context, state) {
            if (state is HospitalListErrorState) {
              stopPaginationLoading();
              showFeedbackMessage(
                state.isLocalizationKey
                    ? context.translate(state.errorMassage)
                    : state.errorMassage,
              );
            } else if (state is HospitalListsLoadedState) {
              _metaUiModel = state.hospitalListResponse.metaUiModel;
              count = state.hospitalListResponse.metaUiModel.total;
              stopPaginationLoading();
              alignPaginationWithApi(
                _metaUiModel.hasPrevious,
                _metaUiModel.hasNext,
                state.hospitalListResponse.hospitalList,
              );
              if (getUpdatedData.isEmpty) {
                empty = true;
              } else {
                empty = false;
              }
            }
          },
          builder: (context, state) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12.h),
                  _buildHeader(context, count),
                  SizedBox(height: 12.h),
                  HospitalSearchBarWidget(
                    controller: _searchController,
                    hintText: context.translate(
                      LocalizationKeys.searchHospitals,
                    ),
                    onChanged: _textChanged,
                    onClear: () {
                      _searchController.clear();
                      _textChanged('');
                    },
                  ),
                  SizedBox(height: 12.h),
                  _buildFilterAndSortRow(context),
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

  Widget _buildContent(BuildContext context, HospitalListsState state) {
    if (state is HospitalListLoadingState) {
      return const Center(child: LoaderWidget());
    }

    if (empty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.local_hospital_outlined,
              size: 64.r,
              color: AppColors.textMuted,
            ),
            SizedBox(height: 16.h),
            Text(
              context.translate(LocalizationKeys.noHospitalsFound),
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonBlackTextColor,
              ),
            ),
            if (currentFilter.hasActiveFilters ||
                _searchController.text.isNotEmpty) ...[
              SizedBox(height: 16.h),
              TextButton(
                onPressed: () {
                  _searchController.clear();
                  _applyFilter(HospitalFilterModel.initial);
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
          _getHospitalListsApiEvent();
        } else if (shouldShowNoMoreData) {
          lastPageCallback();
        }
      },
      listPadding: EdgeInsets.only(bottom: 24.h),
      itemClickable: false,
      itemWidget: (int index) {
        final hospital = getUpdatedData[index];
        final isFav = (state is HospitalListsLoadedState)
            ? state.favoriteHospitalIds.contains(hospital.id) ||
                  hospital.isFavorite
            : hospital.isFavorite;

        return HospitalCardWidget(
          hospital: hospital,
          isFavorite: isFav,
          onFavoriteTap: () {
            currentBloc.add(ToggleFavoriteHospitalEvent(hospital.id));
          },
          onTap: () {
            HospitalDetailsScreen.open(context, hospitalId: hospital.id);
          },
        );
      },
      swipedToRefresh: () {
        _resetPaging();
        _getHospitalListsApiEvent();
      },
      listLength: getUpdatedData.length,
      showPagingLoader: currentLoadingState,
    );
  }
}
