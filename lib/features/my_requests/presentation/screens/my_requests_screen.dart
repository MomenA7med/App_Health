import 'package:app_health/core/pagination_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/domain/entities/meta/meta_ui_model.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/repository/my_requests_repository_factory.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_my_requests_use_case.dart';
import 'package:app_health/features/my_requests/presentation/bloc/my_requests_bloc.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_details_screen.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_inbox_card_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/features/widgets/pagination_widgets/paging_swipe_to_refresh_list_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// "طلباتي": prescription / lab / radiology requests sent by the patient.
class MyRequestsScreen extends StatelessWidget {
  final BaseMyRequestsRepository? repository;

  const MyRequestsScreen({super.key, this.repository});

  static const String routeName = '/my-requests';

  static void open(BuildContext context) => context.push(routeName);

  @override
  Widget build(BuildContext context) {
    return BlocProvider<MyRequestsBloc>(
      create: (_) => MyRequestsBloc(
        getMyRequestsUseCase: GetMyRequestsUseCase(
          repository ?? createMyRequestsRepository(),
        ),
      ),
      child: const _MyRequestsView(),
    );
  }
}

class _MyRequestsView extends BaseStatefulScreenWidget {
  const _MyRequestsView();

  @override
  BaseScreenState<_MyRequestsView> baseScreenCreateState() =>
      _MyRequestsViewState();
}

class _MyRequestsViewState extends BaseScreenState<_MyRequestsView>
    with PaginationManager<RequestInboxItemModel> {
  final TextEditingController _searchController = TextEditingController();
  MetaUiModel _meta = MetaUiModel.emptyOne();
  String _search = '';
  bool _unreadOnly = false;
  int _page = 1;

  MyRequestsBloc get _bloc => context.read<MyRequestsBloc>();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetch() {
    _bloc.add(
      GetMyRequestsEvent(MyRequestsSendModel(search: _search, page: _page)),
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

  void _onSearchChanged(String value) {
    if (value.trim() == _search.trim()) return;
    _search = value;
    _reload();
  }

  Future<void> _openDetails(RequestInboxItemModel request) async {
    await RequestDetailsScreen.open(context, requestId: request.id);
    // Replies, read state or cancellation may have changed.
    if (mounted) _reload();
  }

  void _onStateChanged(BuildContext context, MyRequestsState state) {
    if (state is MyRequestsLoadedState) {
      _meta = MetaUiModel.fromMetaApiModel(state.response.metaApiModel);
      stopPaginationLoading();
      alignPaginationWithApi(
        _meta.hasPrevious,
        _meta.hasNext,
        state.response.items,
      );
    } else if (state is MyRequestsErrorState) {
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

  List<RequestInboxItemModel> get _visibleRequests => _unreadOnly
      ? getUpdatedData.where((r) => r.unreadRepliesCount > 0).toList()
      : getUpdatedData;

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        screenTitle: context.translate(LocalizationKeys.myRequests),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: BlocConsumer<MyRequestsBloc, MyRequestsState>(
            listener: _onStateChanged,
            builder: (context, state) {
              final bool isLoading =
                  state is MyRequestsInitialState ||
                  state is MyRequestsLoadingState;
              final bool hasError =
                  state is MyRequestsErrorState && getUpdatedData.isEmpty;

              return Column(
                children: [
                  SizedBox(height: 12.h),
                  HospitalSearchBarWidget(
                    controller: _searchController,
                    hintText: context.translate(
                      LocalizationKeys.searchByOrderNumber,
                    ),
                    onChanged: _onSearchChanged,
                    onClear: () {
                      _searchController.clear();
                      _onSearchChanged('');
                    },
                  ),
                  SizedBox(height: 12.h),
                  _buildFilters(context),
                  SizedBox(height: 12.h),
                  _buildSectionHeader(context),
                  SizedBox(height: 12.h),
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

  Widget _buildFilters(BuildContext context) {
    Widget chip(String label, bool selected, VoidCallback onTap) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: selected ? AppColors.hospitalBrandTint : AppColors.white,
            borderRadius: BorderRadius.circular(999.r),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              height: 20 / 12,
              fontWeight: FontWeight.w500,
              color: selected
                  ? AppColors.chatBrandText
                  : AppColors.labelSubtitle,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8.w,
        children: [
          chip(
            context.translate(LocalizationKeys.all),
            !_unreadOnly,
            () => setState(() => _unreadOnly = false),
          ),
          chip(
            context.translate(LocalizationKeys.unread),
            _unreadOnly,
            () => setState(() => _unreadOnly = true),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.translate(LocalizationKeys.sentRequests),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              fontWeight: FontWeight.w500,
              color: AppColors.labelSubtitle,
            ),
          ),
        ),
        if (_visibleRequests.isNotEmpty)
          Text(
            context
                .translate(LocalizationKeys.requestsCount)
                .replaceAll('{count}', _visibleRequests.length.toString()),
            style: TextStyle(
              fontSize: 11.sp,
              height: 18 / 11,
              color: AppColors.chatMutedText,
            ),
          ),
      ],
    );
  }

  Widget _buildList(BuildContext context) {
    final requests = _visibleRequests;
    if (requests.isEmpty) {
      return _buildEmpty(context);
    }
    return PagingSwipeToRefreshListWidget(
      reachedEndOfScroll: _loadNextPage,
      swipedToRefresh: _reload,
      itemWidget: (index) => RequestInboxCardWidget(
        key: ValueKey(requests[index].id),
        request: requests[index],
        onTap: () => _openDetails(requests[index]),
      ),
      listLength: requests.length,
      showPagingLoader: currentLoadingState,
      itemClickable: false,
      listPadding: EdgeInsets.only(bottom: 24.h),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _reload(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 80.h),
          Icon(
            Icons.description_outlined,
            size: 56.r,
            color: AppColors.chatMutedText,
          ),
          SizedBox(height: 12.h),
          Text(
            context.translate(
              _unreadOnly
                  ? LocalizationKeys.noUnreadRequests
                  : LocalizationKeys.noRequestsYet,
            ),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
          ),
        ],
      ),
    );
  }
}
