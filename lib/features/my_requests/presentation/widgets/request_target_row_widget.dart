import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A facility the request was sent to, with its reply state.
class RequestTargetRowWidget extends StatelessWidget {
  final RequestTargetModel target;
  final VoidCallback? onTap;

  const RequestTargetRowWidget({super.key, required this.target, this.onTap});

  @override
  Widget build(BuildContext context) {
    final String subtitle = target.hasReply
        ? target.replySummaryLabel
        : context.translate(LocalizationKeys.awaitingReply);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.requestRowBorder),
            ),
            child: Row(
              children: [
                RequestProviderLogo(url: target.logoUrl),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        target.name,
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
                        subtitle,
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
                SizedBox(width: 12.w),
                _buildStatusIcon(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    final bool replied = target.hasReply;
    final bool unavailable =
        target.replyStatus == TargetReplyStatus.unavailable;
    return Container(
      width: 33.r,
      height: 33.r,
      decoration: BoxDecoration(
        color: replied && !unavailable
            ? AppColors.requestSuccessBg
            : AppColors.cardBackground,
        shape: BoxShape.circle,
      ),
      child: Icon(
        !replied
            ? Icons.schedule_rounded
            : unavailable
            ? Icons.close_rounded
            : Icons.check_rounded,
        size: 18.r,
        color: replied && !unavailable
            ? AppColors.requestSuccessText
            : AppColors.labelSubtitle,
      ),
    );
  }
}
