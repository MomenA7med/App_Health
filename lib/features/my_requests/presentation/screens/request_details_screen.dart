import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/repository/my_requests_repository_factory.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/usecases/cancel_request_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_details_use_case.dart';
import 'package:app_health/features/my_requests/presentation/bloc/request_details_bloc.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_reply_screen.dart';
import 'package:app_health/features/my_requests/presentation/widgets/cancel_request_sheet.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_attachments_card_widget.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_target_row_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// One request with the facilities it was sent to and their reply state.
class RequestDetailsScreen extends StatelessWidget {
  final String requestId;
  final BaseMyRequestsRepository? repository;

  const RequestDetailsScreen({
    super.key,
    required this.requestId,
    this.repository,
  });

  static const String routeName = '/request-details';

  static Future<void> open(BuildContext context, {required String requestId}) {
    return context.push<void>(routeName, extra: {'requestId': requestId});
  }

  @override
  Widget build(BuildContext context) {
    final BaseMyRequestsRepository repo =
        repository ?? createMyRequestsRepository();
    return BlocProvider<RequestDetailsBloc>(
      create: (_) => RequestDetailsBloc(
        getRequestDetailsUseCase: GetRequestDetailsUseCase(repo),
        cancelRequestUseCase: CancelRequestUseCase(repo),
      )..add(GetRequestDetailsEvent(requestId)),
      child: _RequestDetailsView(requestId: requestId),
    );
  }
}

class _RequestDetailsView extends BaseStatefulScreenWidget {
  final String requestId;

  const _RequestDetailsView({required this.requestId});

  @override
  BaseScreenState<_RequestDetailsView> baseScreenCreateState() =>
      _RequestDetailsViewState();
}

class _RequestDetailsViewState extends BaseScreenState<_RequestDetailsView> {
  RequestDetailsModel? _details;

  RequestDetailsBloc get _bloc => context.read<RequestDetailsBloc>();

  void _reload() => _bloc.add(GetRequestDetailsEvent(widget.requestId));

  Future<void> _openReply(RequestTargetModel target) async {
    final bool? confirmed = await RequestReplyScreen.open(
      context,
      requestId: widget.requestId,
      targetId: target.targetId,
    );
    if (!mounted) return;
    if (confirmed == true) {
      // The order is confirmed: go back to the requests list.
      context.pop();
    } else {
      // Opening a reply marks it as read.
      _reload();
    }
  }

  Future<void> _onCancelTap(RequestDetailsModel details) async {
    final bool? confirmed = await CancelRequestSheet.show(
      context,
      orderNumber: details.orderNumber,
    );
    if (confirmed == true && mounted) {
      _bloc.add(CancelRequestEvent(details.id));
    }
  }

  void _onStateChanged(BuildContext context, RequestDetailsState state) {
    if (state is RequestDetailsLoadedState) {
      setState(() => _details = state.details);
    } else if (state is RequestCancelledState) {
      showFeedbackMessage(context.translate(LocalizationKeys.requestCancelled));
      setState(() {
        _details = _details?.copyWith(
          status: state.response.status,
          statusLabel: state.response.statusLabel,
          canCancel: false,
        );
      });
      _reload();
    } else if (state is RequestCancelErrorState) {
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
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        screenTitle: context.translate(LocalizationKeys.requestDetails),
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<RequestDetailsBloc, RequestDetailsState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final details = _details;
            if (details == null) {
              if (state is RequestDetailsErrorState) {
                return AppErrorWidget(
                  errorMessage: state.errorMessage,
                  isLocalizationKey: state.isLocalizationKey,
                  onRetry: _reload,
                );
              }
              return const Center(child: LoaderWidget());
            }
            return _buildContent(
              context,
              details,
              isCancelling: state is RequestCancellingState,
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    RequestDetailsModel details, {
    required bool isCancelling,
  }) {
    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async => _reload(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: RequestStatusChip.forDetails(
                      details.status,
                      details.statusLabel,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  RequestReferenceCard(orderNumber: details.orderNumber),
                  SizedBox(height: 12.h),
                  RequestAttachmentsCardWidget(
                    attachments: details.attachments,
                    attachmentsLabel: details.attachmentsLabel,
                    orderDetails: details.orderDetails,
                  ),
                  if (details.attachments.isNotEmpty ||
                      (details.orderDetails ?? '').trim().isNotEmpty)
                    SizedBox(height: 12.h),
                  _buildScopeCard(context, details),
                  SizedBox(height: 12.h),
                  Text(
                    details.targetsLabel,
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 26 / 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.hospitalTextPrimary,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  for (final target in details.targets)
                    RequestTargetRowWidget(
                      target: target,
                      onTap: target.hasReply ? () => _openReply(target) : null,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (details.canCancel)
          RequestFooterBar(
            children: [
              RequestPillButton(
                title: context.translate(LocalizationKeys.cancelRequest),
                outlined: true,
                onPressed: isCancelling ? null : () => _onCancelTap(details),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildScopeCard(BuildContext context, RequestDetailsModel details) {
    if (details.scopeLocation.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.requestScopeBg,
        borderRadius: BorderRadius.circular(22.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.sendScope),
            style: TextStyle(
              fontSize: 16.sp,
              height: 26 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            details.scopeLocation,
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}
