import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// About text, working hours schedule and services & facilities.
class OpticalCenterAboutTabWidget extends StatelessWidget {
  final OpticalCenterProfileModel profile;

  const OpticalCenterAboutTabWidget({super.key, required this.profile});

  Widget _title(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16.sp,
        height: 26 / 16,
        fontWeight: FontWeight.w600,
        color: AppColors.hospitalTextPrimary,
      ),
    );
  }

  Widget _divider() => Container(height: 1, color: AppColors.cardBorder);

  Widget _dayRow(BuildContext context, OpticalCenterWorkingDayModel day) {
    final closed = day.isClosed;
    final label = closed && day.timeLabel.isEmpty
        ? context.translate(LocalizationKeys.closedDay)
        : day.timeLabel;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              day.dayLabel,
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.hospitalHoursTitle,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: closed
                  ? AppColors.cardBackground
                  : AppColors.hospitalOpenBadgeBg,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                fontWeight: FontWeight.w500,
                color: closed
                    ? AppColors.labelSubtitle
                    : AppColors.hospitalOpenBadgeText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final facilities = profile.facilitiesAndServices;
    final schedule = profile.workingHours;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title(context.translate(LocalizationKeys.aboutTheCenter)),
          SizedBox(height: 8.h),
          Text(
            profile.aboutText,
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
          SizedBox(height: 16.h),
          _divider(),
          SizedBox(height: 16.h),
          _title(context.translate(LocalizationKeys.workingHours)),
          SizedBox(height: 8.h),
          if (schedule.isNotEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.hospitalHoursBg,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: AppColors.hospitalHoursBorder),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < schedule.length; i++) ...[
                    if (i > 0) _divider(),
                    _dayRow(context, schedule[i]),
                  ],
                ],
              ),
            ),
          if (profile.workingHoursNote.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Text(
              profile.workingHoursNote,
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                color: AppColors.hospitalHoursNote,
              ),
            ),
          ],
          SizedBox(height: 16.h),
          _divider(),
          SizedBox(height: 16.h),
          _title(context.translate(LocalizationKeys.servicesAndFacilities)),
          SizedBox(height: 8.h),
          if (facilities.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: facilities.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 8.h,
                mainAxisExtent: 40.h,
              ),
              itemBuilder: (context, index) => Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: AppColors.hospitalFacilityBg,
                  borderRadius: BorderRadius.circular(11.r),
                  border: Border.all(color: AppColors.hospitalFacilityBorder),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: const BoxDecoration(
                        color: AppColors.colorPrimary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 7.w),
                    Expanded(
                      child: Text(
                        facilities[index],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 20 / 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.hospitalFacilityText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
