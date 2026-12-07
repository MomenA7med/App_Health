import 'package:app_health/features/chat/presentation/screens/conversations_screen.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/call_push/data/datasources/call_push_service.dart';
import 'package:app_health/features/call_push/data/datasources/call_ringer.dart';
import 'package:app_health/features/doctor_calls/presentation/bloc/doctor_calls_bloc.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_hub_service.dart';
import 'package:app_health/features/emergency_call/data/datasources/call_permissions.dart';
import 'package:app_health/features/emergency_call/data/datasources/emergency_call_api_manager.dart';
import 'package:app_health/features/emergency_call/data/repository/emergency_call_repository.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_doctor_call_repository.dart';
import 'package:app_health/features/emergency_call/presentation/bloc/emergency_call_bloc.dart'
    show CallPermissionRequester;
import 'package:app_health/features/emergency_call/presentation/widgets/zego_call_view.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_buttons/app_outlined_button.dart';
import 'package:app_health/local_storage/local_storage_manager.dart';
import 'package:app_health/logic/user_manager.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

/// Builds the live call view. Tests replace the Zego view with this.
typedef DoctorCallViewBuilder =
    Widget Function(BuildContext context, DoctorInCallState state);

class DoctorHomeScreen extends StatelessWidget {
  final BaseDoctorCallRepository? repository;
  final BaseCallHubService? hubService;
  final CallPermissionRequester? requestPermissions;
  final DoctorCallViewBuilder? callViewBuilder;
  final VoidCallback? onLogout;
  final BaseCallRinger? ringer;

  const DoctorHomeScreen({
    super.key,
    this.repository,
    this.hubService,
    this.requestPermissions,
    this.callViewBuilder,
    this.onLogout,
    this.ringer,
  });

  static const String routeName = '/doctor-home';

  static void open({required BuildContext context}) {
    context.go(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final BaseCallRinger? callRinger =
        ringer ??
        (GetIt.I.isRegistered<BaseCallRinger>()
            ? GetIt.I<BaseCallRinger>()
            : null);
    return BlocProvider<DoctorCallsBloc>(
      create: (_) => DoctorCallsBloc(
        repository:
            repository ??
            EmergencyCallRepository(
              EmergencyCallApiManager(GetIt.I<DioApiManager>()),
            ),
        hubService:
            hubService ?? CallHubService(GetIt.I<LocalStorageManager>()),
        requestPermissions: requestPermissions ?? requestCallPermissions,
        ringer: callRinger,
      )..add(const StartDoctorCallsEvent()),
      child: _DoctorHomeView(
        ringer: callRinger,
        callViewBuilder: callViewBuilder,
        onLogout: onLogout,
      ),
    );
  }
}

class _DoctorHomeView extends StatefulWidget {
  final DoctorCallViewBuilder? callViewBuilder;
  final VoidCallback? onLogout;
  final BaseCallRinger? ringer;

  const _DoctorHomeView({this.callViewBuilder, this.onLogout, this.ringer});

  @override
  State<_DoctorHomeView> createState() => _DoctorHomeViewState();
}

class _DoctorHomeViewState extends State<_DoctorHomeView>
    with WidgetsBindingObserver {
  DoctorCallsBloc get _bloc => context.read<DoctorCallsBloc>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _preparePush();
  }

  /// Asks for the ringing permissions, then registers this device.
  Future<void> _preparePush() async {
    try {
      await widget.ringer?.requestPermissions();
      if (GetIt.I.isRegistered<CallPushService>()) {
        await GetIt.I<CallPushService>().registerDevice();
      }
    } catch (error) {
      debugPrint('Call push setup failed: $error');
    }
  }

  Future<void> _logout() async {
    if (GetIt.I.isRegistered<CallPushService>()) {
      await GetIt.I<CallPushService>().unregisterDevice();
    }
    await GetIt.I<UserMangers>().signOut();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _bloc.add(const RefreshDoctorCallsEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    final DoctorCallsState current = context.watch<DoctorCallsBloc>().state;
    return PopScope(
      // Back must not drop an ongoing call.
      canPop: current is! DoctorInCallState,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          ZegoUIKitPrebuiltCallController().hangUp(
            context,
            showConfirmation: true,
          );
        }
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<DoctorCallsBloc, DoctorCallsState>(
            listenWhen: (previous, next) =>
                next is DoctorCallIncomingState &&
                previous is! DoctorCallIncomingState,
            listener: (_, _) {
              if (widget.ringer != null) return;
              HapticFeedback.vibrate();
              SystemSound.play(SystemSoundType.alert);
            },
          ),
          // A call must not stay hidden under the messages screens.
          BlocListener<DoctorCallsBloc, DoctorCallsState>(
            listenWhen: (previous, next) =>
                previous is DoctorCallsWaitingState &&
                next is! DoctorCallsWaitingState,
            listener: (context, _) {
              final ModalRoute<Object?>? home = ModalRoute.of(this.context);
              if (home == null || home.isCurrent) return;
              Navigator.of(this.context).popUntil((route) => route == home);
            },
          ),
        ],
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: current is DoctorInCallState
              ? _buildInCall(context, current)
              : SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.w,
                      vertical: 24.h,
                    ),
                    child: _buildBody(context, current),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, DoctorCallsState state) {
    return switch (state) {
      DoctorCallsWaitingState() => _buildWaiting(context, state),
      DoctorCallIncomingState() => _buildIncoming(context, state),
      DoctorCallConnectingState() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const LoaderWidget(),
            SizedBox(height: 16.h),
            _title(context.translate(LocalizationKeys.connectingCall)),
          ],
        ),
      ),
      DoctorInCallState() => const SizedBox.shrink(),
    };
  }

  Widget _buildWaiting(BuildContext context, DoctorCallsWaitingState state) {
    final bool isEnglish = Directionality.of(context) == TextDirection.ltr;
    final String name = GetIt.I.isRegistered<UserMangers>()
        ? GetIt.I<UserMangers>().getUserName(isEnglish)
        : '';
    final String? noticeKey = switch (state.notice) {
      null => null,
      DoctorCallNotice.ended => LocalizationKeys.callEndedTitle,
      DoctorCallNotice.rejected => LocalizationKeys.doctorCallRejected,
      DoctorCallNotice.cancelled => LocalizationKeys.doctorCallCancelled,
      DoctorCallNotice.missed => LocalizationKeys.doctorCallMissed,
      DoctorCallNotice.connectionFailed =>
        LocalizationKeys.callConnectionFailedMessage,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        _icon(Icons.ring_volume_rounded),
        SizedBox(height: 24.h),
        if (name.isNotEmpty) ...[_title(name), SizedBox(height: 8.h)],
        _title(context.translate(LocalizationKeys.waitingForCalls)),
        SizedBox(height: 8.h),
        _subtitle(
          context.translate(
            state.isLive
                ? LocalizationKeys.waitingForCallsHint
                : LocalizationKeys.callsPollingHint,
          ),
        ),
        if (noticeKey != null) ...[
          SizedBox(height: 24.h),
          CallNoticeWidget(message: context.translate(noticeKey)),
        ],
        const Spacer(),
        AppOutlinedButton(
          onPressed: () =>
              ConversationsScreen.open(context, canStartConversation: false),
          borderColor: AppColors.colorPrimary,
          textColor: AppColors.colorPrimary,
          child: Text(context.translate(LocalizationKeys.messages)),
        ),
        SizedBox(height: 12.h),
        AppOutlinedButton(
          onPressed: widget.onLogout ?? _logout,
          borderColor: AppColors.colorPrimary,
          textColor: AppColors.colorPrimary,
          child: Text(context.translate(LocalizationKeys.logout)),
        ),
      ],
    );
  }

  Widget _buildIncoming(BuildContext context, DoctorCallIncomingState state) {
    final String patientName = state.call.patient?.name ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        _icon(Icons.video_call_rounded),
        SizedBox(height: 24.h),
        _title(
          context.translate(
            state.isOngoing
                ? LocalizationKeys.ongoingCallTitle
                : LocalizationKeys.incomingCallTitle,
          ),
        ),
        if (patientName.isNotEmpty) ...[
          SizedBox(height: 8.h),
          _subtitle(patientName),
        ],
        if (state.isPermissionDenied) ...[
          SizedBox(height: 24.h),
          CallNoticeWidget(
            message: context.translate(LocalizationKeys.callPermissionMessage),
          ),
          TextButton(
            onPressed: openCallPermissionSettings,
            child: Text(context.translate(LocalizationKeys.openSettings)),
          ),
        ],
        const Spacer(),
        AppElevatedButton.withTitle(
          key: const ValueKey('doctor_accept_button'),
          title: context.translate(
            state.isOngoing
                ? LocalizationKeys.rejoinCall
                : LocalizationKeys.acceptCall,
          ),
          color: AppColors.colorPrimary,
          onPressed: () => _bloc.add(const AcceptDoctorCallEvent()),
        ),
        SizedBox(height: 12.h),
        AppElevatedButton.withTitle(
          key: const ValueKey('doctor_reject_button'),
          title: context.translate(
            state.isOngoing
                ? LocalizationKeys.endCall
                : LocalizationKeys.rejectCall,
          ),
          color: AppColors.redButtonColor,
          onPressed: () => _bloc.add(const RejectDoctorCallEvent()),
        ),
      ],
    );
  }

  Widget _icon(IconData icon) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(24.r),
        decoration: const BoxDecoration(
          color: AppColors.colorSecondary,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 56.r, color: AppColors.colorPrimary),
      ),
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 20.sp,
        fontWeight: FontWeight.bold,
        color: AppColors.buttonBlackTextColor,
      ),
    );
  }

  Widget _subtitle(String text) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
    );
  }

  Widget _buildInCall(BuildContext context, DoctorInCallState state) {
    return Stack(
      children: [
        Positioned.fill(
          child:
              widget.callViewBuilder?.call(context, state) ??
              ZegoCallView(
                token: state.token,
                onJoined: () => _bloc.add(const DoctorCallRoomJoinedEvent()),
                onLoginFailed: () =>
                    _bloc.add(const DoctorCallRoomLoginFailedEvent()),
                onLocalHangUp: () =>
                    _bloc.add(const DoctorCallLocalHangUpEvent()),
                onRemoteHangUp: () =>
                    _bloc.add(const DoctorCallRemoteHangUpEvent()),
                renewToken: _bloc.renewToken,
              ),
        ),
        if (state.isPatientDisconnected)
          PositionedDirectional(
            top: MediaQuery.paddingOf(context).top + 12.h,
            start: 16.w,
            end: 16.w,
            child: CallDisconnectedBanner(
              message: context.translate(
                LocalizationKeys.patientDisconnectedMessage,
              ),
            ),
          ),
      ],
    );
  }
}

/// A highlighted one-line message.
class CallNoticeWidget extends StatelessWidget {
  final String message;

  const CallNoticeWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.warningBannerBg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 13.sp,
          color: AppColors.buttonBlackTextColor,
        ),
      ),
    );
  }
}
