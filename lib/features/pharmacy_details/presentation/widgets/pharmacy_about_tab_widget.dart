import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/pharmacy_details/data/models/pharmacy_profile_response_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PharmacyAboutTabWidget extends StatelessWidget {
  final PharmacyProfileModel pharmacy;

  const PharmacyAboutTabWidget({
    super.key,
    required this.pharmacy,
  });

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

  Widget _buildScheduleRow({
    required String days,
    required String hours,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      child: Row(
        children: [
          SizedBox(
            width: 118.w,
            child: Text(
              days,
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.hospitalHoursTitle,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              hours,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                color: AppColors.pharmacyScheduleText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveHours = pharmacy.workingHoursStatus.isNotEmpty
        ? pharmacy.workingHoursStatus
        : (pharmacy.isTwentyFourHours
            ? context.translate(LocalizationKeys.open24Hours)
            : context.translate(LocalizationKeys.openNow));

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // About pharmacy
          if (pharmacy.aboutText.isNotEmpty) ...[
            _title(context.translate(LocalizationKeys.aboutPharmacy)),
            SizedBox(height: 8.h),
            Text(
              pharmacy.aboutText,
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                color: AppColors.labelSubtitle,
              ),
            ),
            SizedBox(height: 16.h),
            Container(height: 1, color: AppColors.cardBorder),
            SizedBox(height: 16.h),
          ],

          // Working hours
          _title(context.translate(LocalizationKeys.workingHours)),
          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.hospitalHoursBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.hospitalHoursBorder),
            ),
            child: Column(
              children: [
                _buildScheduleRow(
                  days: context.translate(LocalizationKeys.saturdayToThursday),
                  hours: effectiveHours,
                ),
                Container(
                  height: 1,
                  margin: EdgeInsets.symmetric(horizontal: 12.w),
                  color: AppColors.pharmacyScheduleDivider,
                ),
                _buildScheduleRow(
                  days: context.translate(LocalizationKeys.friday),
                  hours: effectiveHours,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
