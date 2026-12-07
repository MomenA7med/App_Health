import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_permissions.dart';
import 'package:app_health/features/emergency_call/data/datasources/emergency_call_api_manager.dart';
import 'package:app_health/features/emergency_call/data/repository/emergency_call_repository.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';
import 'package:app_health/features/emergency_call/presentation/bloc/emergency_call_bloc.dart';
import 'package:app_health/features/emergency_call/presentation/widgets/emergency_call_views.dart';
import 'package:app_health/features/emergency_call/presentation/widgets/zego_call_view.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/widgets/dialogs/app_dialog.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

/// Builds the live call view. Tests replace the Zego view with this.
typedef EmergencyCallViewBuilder =
    Widget Function(BuildContext context, EmergencyCallInCallState state);

class EmergencyCallScreen extends StatelessWidget {
  final EmergencyDoctorModel doctor;
  final BaseEmergencyCallRepository? repository;
  final BaseCallHubService? hubService;
  final CallPermissionRequester? requestPermissions;
  final EmergencyCallViewBuilder? callViewBuilder;

  const EmergencyCallScreen({
    super.key,
    required this.doctor,
    this.repository,
    this.hubService,
    this.requestPermissions,
    this.callViewBuilder,
  });

  static const String routeName = '/emergency-call';

  static void open({
    required BuildContext context,
    required EmergencyDoctorModel doctor,
  }) {
    context.push(routeName, extra: doctor);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<EmergencyCallBloc>(
      create: (_) => EmergencyCallBloc(
        doctorId: doctor.id,
        repository:
            repository ??
            EmergencyCallRepository(
              EmergencyCallApiManager(GetIt.I<DioApiManager>()),
            ),
        // One hub connection per call; the bloc disconnects it on close.
        hubService:
            hubService ?? CallHubService(GetIt.I<LocalStorageManager>()),
        requestPermissions: requestPermissions ?? requestCallPermissions,
      )..add(const StartEmergencyCallEvent()),
      child: _EmergencyCallView(
        doctor: doctor,
        callViewBuilder: callViewBuilder,
      ),
    );
  }
}

class _EmergencyCallView extends StatefulWidget {
  final EmergencyDoctorModel doctor;
  final EmergencyCallViewBuilder? callViewBuilder;

  const _EmergencyCallView({required this.doctor, this.callViewBuilder});

  @override
  State<_EmergencyCallView> createState() => _EmergencyCallViewState();
}

class _EmergencyCallViewState extends State<_EmergencyCallView>
    with WidgetsBindingObserver {
  EmergencyCallBloc get _bloc => context.read<EmergencyCallBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Hub events may have been missed while in the background.
    if (state == AppLifecycleState.resumed) {
      _bloc.add(const RefreshEmergencyCallStatusEvent());
    }
  }

  void _close() {
    if (context.canPop()) context.pop();
  }

  void _confirmCancel() {
    AppDialog.showAppDialog(
      context: context,
      iconPath: AppAssetPaths.phoneIcon,
      title: context.translate(LocalizationKeys.cancelCallConfirm),
      cancelLbl: context.translate(LocalizationKeys.no),
      actionLbl: context.translate(LocalizationKeys.cancelCall),
      action: () => _bloc.add(const CancelEmergencyCallEvent()),
    );
  }

  void _onBackPressed() {
    final EmergencyCallState state = _bloc.state;
    switch (state) {
      case EmergencyCallPreparingState():
      case EmergencyCallRingingState():
      case EmergencyCallConnectingState():
        _confirmCancel();
      case EmergencyCallInCallState():
        // Zego asks for confirmation, then reports a local hang-up.
        ZegoUIKitPrebuiltCallController().hangUp(
          context,
          showConfirmation: true,
        );
      case EmergencyCallFailedState():
      case EmergencyCallPermissionDeniedState():
        _bloc.add(const CancelEmergencyCallEvent());
      case EmergencyCallEndedState():
      case EmergencyCallClosedState():
        _close();
    }
  }

  void _onStateChanged(BuildContext context, EmergencyCallState state) {
    if (state is EmergencyCallClosedState) {
      _close();
    } else if (state is EmergencyCallEndedState &&
        state.reviewErrorMessage != null) {
      showFeedbackMessage(
        state.isReviewErrorLocalizationKey
            ? context.translate(state.reviewErrorMessage!)
            : state.reviewErrorMessage!,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackPressed();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: BlocConsumer<EmergencyCallBloc, EmergencyCallState>(
          listener: _onStateChanged,
          builder: (context, state) {
            if (state is EmergencyCallInCallState) {
              return _buildInCall(context, state);
            }
            return SafeArea(child: _buildBody(context, state));
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, EmergencyCallState state) {
    switch (state) {
      case EmergencyCallPreparingState():
      case EmergencyCallRingingState():
      case EmergencyCallConnectingState():
        return CallRingingView(
          doctor: widget.doctor,
          isConnecting: state is EmergencyCallConnectingState,
          onCancel: _confirmCancel,
        );
      case EmergencyCallPermissionDeniedState():
        return CallMessageView(
          icon: Icons.videocam_off_rounded,
          title: context.translate(LocalizationKeys.callPermissionTitle),
          message: context.translate(LocalizationKeys.callPermissionMessage),
          primaryLabel: context.translate(LocalizationKeys.openSettings),
          onPrimary: openCallPermissionSettings,
          secondaryLabel: context.translate(LocalizationKeys.tryAgain),
          onSecondary: () => _bloc.add(const StartEmergencyCallEvent()),
        );
      case EmergencyCallFailedState():
        return CallFailedView(
          state: state,
          onTryAgain: () => _bloc.add(const StartEmergencyCallEvent()),
          onChooseAnotherDoctor: () =>
              _bloc.add(const CancelEmergencyCallEvent()),
        );
      case EmergencyCallEndedState():
        return CallEndedView(
          doctor: widget.doctor,
          state: state,
          onSubmitReview: (rating, comment) => _bloc.add(
            SubmitEmergencyCallReviewEvent(rating: rating, comment: comment),
          ),
          onClose: _close,
        );
      case EmergencyCallInCallState():
      case EmergencyCallClosedState():
        return const SizedBox.shrink();
    }
  }

  Widget _buildInCall(BuildContext context, EmergencyCallInCallState state) {
    return Stack(
      children: [
        Positioned.fill(
          child:
              widget.callViewBuilder?.call(context, state) ??
              _buildZegoCall(context, state),
        ),
        if (state.isDoctorDisconnected)
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + 12.h,
            start: 16.w,
            end: 16.w,
            child: CallDisconnectedBanner(
              message: context.translate(
                LocalizationKeys.doctorDisconnectedMessage,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildZegoCall(BuildContext context, EmergencyCallInCallState state) {
    return ZegoCallView(
      token: state.token,
      onJoined: () => _bloc.add(const EmergencyCallRoomJoinedEvent()),
      onLoginFailed: () => _bloc.add(const EmergencyCallRoomLoginFailedEvent()),
      onLocalHangUp: () => _bloc.add(const EmergencyCallLocalHangUpEvent()),
      onRemoteHangUp: () => _bloc.add(const EmergencyCallRemoteHangUpEvent()),
      renewToken: _bloc.renewToken,
    );
  }
}
