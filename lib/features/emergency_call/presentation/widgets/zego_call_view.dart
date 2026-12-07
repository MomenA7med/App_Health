import 'package:app_health/logic/user_manager.dart';
import 'package:app_health/features/emergency_call/data/models/call_token_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

/// The ZegoCloud one-on-one video view, shared by patient and doctor.
class ZegoCallView extends StatelessWidget {
  final CallTokenModel token;
  final VoidCallback onJoined;
  final VoidCallback onLoginFailed;
  final VoidCallback onLocalHangUp;
  final VoidCallback onRemoteHangUp;
  final Future<String?> Function() renewToken;

  const ZegoCallView({
    super.key,
    required this.token,
    required this.onJoined,
    required this.onLoginFailed,
    required this.onLocalHangUp,
    required this.onRemoteHangUp,
    required this.renewToken,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnglish = Directionality.of(context) == TextDirection.ltr;
    final String name = GetIt.I.isRegistered<UserMangers>()
        ? GetIt.I<UserMangers>().getUserName(isEnglish)
        : '';

    return ZegoUIKitPrebuiltCall(
      key: ValueKey(token.roomId),
      appID: token.appId,
      // Authenticate with the backend-issued token, never the AppSign.
      appSign: '',
      token: token.token,
      userID: token.userId,
      userName: name.isEmpty ? token.userId : name,
      callID: token.roomId,
      config: ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall(),
      events: ZegoUIKitPrebuiltCallEvents(
        // Don't run the default action: it pops the screen, and the bloc
        // decides what to show instead.
        onCallEnd: (event, defaultAction) {
          if (event.reason == ZegoCallEndReason.localHangUp) {
            onLocalHangUp();
          } else {
            onRemoteHangUp();
          }
        },
        room: ZegoCallRoomEvents(
          onStateChanged: (roomState) {
            switch (roomState.reason) {
              case ZegoRoomStateChangedReason.Logined:
                onJoined();
              case ZegoRoomStateChangedReason.LoginFailed:
              case ZegoRoomStateChangedReason.ReconnectFailed:
                onLoginFailed();
              default:
                break;
            }
          },
          // Called 30 s before expiry; this callback must return now, so
          // the new token is applied when it arrives.
          onTokenExpired: (remainSeconds) {
            renewToken().then((newToken) {
              if (newToken != null && newToken.isNotEmpty) {
                ZegoUIKitPrebuiltCallController().room.renewToken(newToken);
              }
            });
            return null;
          },
        ),
      ),
    );
  }
}

/// A notice laid over the video when the other side drops out.
class CallDisconnectedBanner extends StatelessWidget {
  final String message;

  const CallDisconnectedBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparentColor,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.warningBannerBg,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 20.r,
              color: AppColors.redButtonColor,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.buttonBlackTextColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
