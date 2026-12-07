import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Section title with a doctors count chip. A [subtitle] turns it into the
/// highlighted box shown above general practitioners.
class EmergencySectionHeaderWidget extends StatelessWidget {
  final String title;
  final int count;
  final String? subtitle;

  const EmergencySectionHeaderWidget({
    super.key,
    required this.title,
    required this.count,
    this.subtitle,
  });

  String _countLabel(BuildContext context) {
    final String key = switch (count) {
      1 => LocalizationKeys.oneDoctorCount,
      2 => LocalizationKeys.twoDoctorsCount,
      >= 3 && <= 10 => LocalizationKeys.fewDoctorsCount,
      _ => LocalizationKeys.manyDoctorsCount,
    };
    return context.translate(key).replaceAll('{count}', '$count');
  }

  @override
  Widget build(BuildContext context) {
    final bool isHighlighted = subtitle != null;
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: isHighlighted ? EdgeInsets.all(14.r) : EdgeInsets.zero,
      decoration: isHighlighted
          ? BoxDecoration(
              color: AppColors.colorSecondary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16.r),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.buttonBlackTextColor,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.colorSecondary,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  _countLabel(context),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryColor,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            SizedBox(height: 4.h),
            Text(
              subtitle!,
              style: TextStyle(fontSize: 12.sp, color: AppColors.labelSubtitle),
            ),
          ],
        ],
      ),
    );
  }
}

class NoSpecialistBannerWidget extends StatelessWidget {
  final String specialtyName;

  const NoSpecialistBannerWidget({super.key, required this.specialtyName});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.warningBannerBg,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context
                      .translate(LocalizationKeys.noSpecialistAvailableTitle)
                      .replaceAll('{specialty}', specialtyName),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.buttonBlackTextColor,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  context.translate(
                    LocalizationKeys.noSpecialistAvailableSubtitle,
                  ),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.labelSubtitle,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          CircleAvatar(
            radius: 18.r,
            backgroundColor: AppColors.warningBannerIconBg,
            child: Icon(
              Icons.access_time_rounded,
              size: 20.r,
              color: AppColors.pendingWarningText,
            ),
          ),
        ],
      ),
    );
  }
}

class ChooseAnotherSpecialtyButton extends StatelessWidget {
  final VoidCallback onTap;

  const ChooseAnotherSpecialtyButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.symmetric(vertical: 12.h),
          side: const BorderSide(color: AppColors.borderLight),
          shape: const StadiumBorder(),
        ),
        child: Text(
          context.translate(LocalizationKeys.chooseAnotherSpecialty),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondaryColor,
          ),
        ),
      ),
    );
  }
}

class NoEmergencyDoctorsWidget extends StatelessWidget {
  final String specialtyName;
  final VoidCallback onChooseAnotherSpecialty;
  final VoidCallback? onClearFilters;

  const NoEmergencyDoctorsWidget({
    super.key,
    required this.specialtyName,
    required this.onChooseAnotherSpecialty,
    this.onClearFilters,
  });

  Widget _circle(double radius, Color background, IconData icon, Color color) {
    return CircleAvatar(
      radius: radius.r,
      backgroundColor: background,
      child: Icon(icon, size: radius.r * 0.8, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 48.h),
        SizedBox(
          width: 140.r,
          height: 100.r,
          child: Stack(
            children: [
              PositionedDirectional(
                end: 0,
                top: 28.r,
                child: _circle(
                  30,
                  AppColors.surfaceMuted,
                  Icons.person_outline_rounded,
                  AppColors.textSecondary,
                ),
              ),
              PositionedDirectional(
                start: 20.r,
                top: 0,
                child: _circle(
                  44,
                  AppColors.colorSecondary,
                  Icons.person_outline_rounded,
                  AppColors.textSecondaryColor,
                ),
              ),
              PositionedDirectional(
                start: 6.r,
                bottom: 0,
                child: _circle(
                  17,
                  AppColors.white,
                  Icons.access_time_rounded,
                  AppColors.textSecondaryColor,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 24.h),
        Text(
          context.translate(LocalizationKeys.noEmergencyDoctorsTitle),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.buttonBlackTextColor,
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          context
              .translate(LocalizationKeys.noEmergencyDoctorsSubtitle)
              .replaceAll('{specialty}', specialtyName),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.sp, color: AppColors.labelSubtitle),
        ),
        SizedBox(height: 20.h),
        ChooseAnotherSpecialtyButton(onTap: onChooseAnotherSpecialty),
        if (onClearFilters != null) ...[
          SizedBox(height: 8.h),
          TextButton(
            onPressed: onClearFilters,
            child: Text(
              context.translate(LocalizationKeys.clearAll),
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.colorPrimary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
