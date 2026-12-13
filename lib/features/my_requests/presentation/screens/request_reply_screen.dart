import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/data/repository/my_requests_repository_factory.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/usecases/confirm_request_target_use_case.dart';
import 'package:app_health/features/my_requests/domain/usecases/get_request_reply_use_case.dart';
import 'package:app_health/features/my_requests/presentation/bloc/request_reply_bloc.dart';
import 'package:app_health/features/my_requests/presentation/screens/request_confirmed_screen.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_delivery_card_widget.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_reply_items_card_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// A facility's reply (available items and prices) with a confirm action.
/// Pops with `true` once the order is confirmed.
class RequestReplyScreen extends StatelessWidget {
  final String requestId;
  final String targetId;
  final BaseMyRequestsRepository? repository;

  const RequestReplyScreen({
    super.key,
    required this.requestId,
    required this.targetId,
    this.repository,
  });

  static const String routeName = '/request-reply';

  static Future<bool?> open(
    BuildContext context, {
    required String requestId,
    required String targetId,
  }) {
    return context.push<bool>(
      routeName,
      extra: {'requestId': requestId, 'targetId': targetId},
    );
  }

  @override
  Widget build(BuildContext context) {
    final BaseMyRequestsRepository repo =
        repository ?? createMyRequestsRepository();
    final params = RequestTargetParams(
      requestId: requestId,
      targetId: targetId,
    );
    return BlocProvider<RequestReplyBloc>(
      create: (_) => RequestReplyBloc(
        getRequestReplyUseCase: GetRequestReplyUseCase(repo),
        confirmRequestTargetUseCase: ConfirmRequestTargetUseCase(repo),
      )..add(GetRequestReplyEvent(params)),
      child: _RequestReplyView(params: params),
    );
  }
}

class _RequestReplyView extends BaseStatefulScreenWidget {
  final RequestTargetParams params;

  const _RequestReplyView({required this.params});

  @override
  BaseScreenState<_RequestReplyView> baseScreenCreateState() =>
      _RequestReplyViewState();
}

class _RequestReplyViewState extends BaseScreenState<_RequestReplyView> {
  final TextEditingController _addressController = TextEditingController();
  RequestReplyModel? _reply;
  bool _isDelivery = false;
  bool _showAddressError = false;

  RequestReplyBloc get _bloc => context.read<RequestReplyBloc>();

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  String _title(BuildContext context) {
    switch (_reply?.requestType ?? RequestType.prescription) {
      case RequestType.prescription:
        return context.translate(LocalizationKeys.pharmacyReply);
      case RequestType.labTest:
        return context.translate(LocalizationKeys.laboratoryReply);
      case RequestType.radiologyScan:
        return context.translate(LocalizationKeys.radiologyReply);
    }
  }

  void _reload() => _bloc.add(GetRequestReplyEvent(widget.params));

  void _onConfirmTap() {
    if (_isDelivery && _addressController.text.trim().isEmpty) {
      setState(() => _showAddressError = true);
      return;
    }
    _bloc.add(ConfirmRequestReplyEvent(widget.params));
  }

  Future<void> _onConfirmed(RequestConfirmationModel confirmation) async {
    await RequestConfirmedScreen.open(
      context,
      confirmation: confirmation,
      deliveryAddress: _isDelivery ? _addressController.text.trim() : null,
    );
    // Either way the order is confirmed: leave this reply screen.
    if (mounted) context.pop(true);
  }

  void _onStateChanged(BuildContext context, RequestReplyState state) {
    if (state is RequestReplyLoadedState) {
      setState(() => _reply = state.reply);
    } else if (state is RequestConfirmedState) {
      _onConfirmed(state.confirmation);
    } else if (state is RequestConfirmErrorState) {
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
      appBar: CustomAppBar(screenTitle: _title(context)),
      body: SafeArea(
        top: false,
        child: BlocConsumer<RequestReplyBloc, RequestReplyState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final reply = _reply;
            if (reply == null) {
              if (state is RequestReplyErrorState) {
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
              reply,
              isConfirming: state is RequestConfirmingState,
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    RequestReplyModel reply, {
    required bool isConfirming,
  }) {
    // Delivery only applies to pharmacy orders that can still be confirmed.
    final bool showDelivery =
        reply.requestType == RequestType.prescription && reply.canConfirm;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
            child: Column(
              children: [
                _buildProviderCard(context, reply),
                SizedBox(height: 16.h),
                RequestReplyItemsCardWidget(reply: reply),
                if (showDelivery) ...[
                  SizedBox(height: 16.h),
                  RequestDeliveryCardWidget(
                    isDelivery: _isDelivery,
                    addressController: _addressController,
                    showAddressError: _showAddressError,
                    onChanged: (value) => setState(() {
                      _isDelivery = value;
                      _showAddressError = false;
                    }),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (reply.canConfirm)
          RequestFooterBar(
            children: [
              RequestPillButton(
                title: context.translate(LocalizationKeys.confirmOrder),
                isLoading: isConfirming,
                onPressed: _onConfirmTap,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildProviderCard(BuildContext context, RequestReplyModel reply) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.requestRowBorder),
      ),
      child: Row(
        children: [
          RequestProviderLogo(url: reply.logoUrl),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reply.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    height: 26 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.hospitalTextPrimary,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context
                      .translate(LocalizationKeys.requestLabel)
                      .replaceAll('{number}', reply.orderNumber),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    color: AppColors.labelSubtitle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
