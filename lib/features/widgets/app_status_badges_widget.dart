import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Status chips shown under a provider name (hospital, medical center) (insurance, working hours and
/// specialties count), shared by the hospital card and the hospital profile.
class AppStatusBadgesWidget extends StatelessWidget {
  final bool acceptsInsurance;
  final String workingHoursStatus;
  final String specialtiesLabel;
  final int specialtiesCount;

  const AppStatusBadgesWidget({
    super.key,
    required this.acceptsInsurance,
    required this.workingHoursStatus,
    required this.specialtiesLabel,
    required this.specialtiesCount,
  });

  @override
  Widget build(BuildContext context) {
    final specialtiesText = specialtiesLabel.isNotEmpty
        ? specialtiesLabel
        : specialtiesCount > 0
        ? '$specialtiesCount ${context.translate(LocalizationKeys.specialties)}'
        : '';

    return Wrap(
      spacing: 8.w,
      runSpacing: 6.h,
      children: [
        if (acceptsInsurance)
          _StatusBadge(
            text: context.translate(LocalizationKeys.acceptsInsurance),
            backgroundColor: AppColors.lightBlue,
            textColor: AppColors.emergencyBadgeText,
          ),
        if (workingHoursStatus.isNotEmpty)
          _StatusBadge(
            text: workingHoursStatus,
            backgroundColor: AppColors.hospitalBrandTint,
            textColor: AppColors.chatBrandText,
          ),
        if (specialtiesText.isNotEmpty)
          _StatusBadge(
            text: specialtiesText,
            backgroundColor: AppColors.cardBackground,
            textColor: AppColors.labelSubtitle,
          ),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;

  const _StatusBadge({
    required this.text,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28.h,
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              height: 20 / 12,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
