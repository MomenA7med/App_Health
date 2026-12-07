import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/hospital_details/data/models/hospital_profile_response_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class HospitalAboutTabWidget extends StatelessWidget {
  final HospitalProfileModel hospital;

  const HospitalAboutTabWidget({super.key, required this.hospital});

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

  Widget _divider() {
    return Container(height: 1, color: AppColors.cardBorder);
  }

  @override
  Widget build(BuildContext context) {
    final services = hospital.services;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // نبذة عن المستشفى
          _title(context.translate(LocalizationKeys.aboutTheHospital)),
          SizedBox(height: 8.h),
          Text(
            hospital.aboutText.isNotEmpty
                ? hospital.aboutText
                : context.translate(LocalizationKeys.aboutTheHospital),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
          SizedBox(height: 16.h),
          _divider(),
          SizedBox(height: 16.h),

          // مواعيد العمل
          _title(context.translate(LocalizationKeys.workingHours)),
          SizedBox(height: 8.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: AppColors.hospitalHoursBg,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.hospitalHoursBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    context.translate(LocalizationKeys.receptionAndEmergency),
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
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.hospitalOpenBadgeBg,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    hospital.workingHoursStatus.isNotEmpty
                        ? hospital.workingHoursStatus
                        : context.translate(LocalizationKeys.available24Hours),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 20 / 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.hospitalOpenBadgeText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            context.translate(LocalizationKeys.clinicsHoursVaryBySpecialty),
            style: TextStyle(
              fontSize: 12.sp,
              height: 20 / 12,
              color: AppColors.hospitalHoursNote,
            ),
          ),
          SizedBox(height: 16.h),
          _divider(),
          SizedBox(height: 16.h),

          // الخدمات والمرافق
          _title(context.translate(LocalizationKeys.servicesAndFacilities)),
          SizedBox(height: 8.h),
          if (services.isNotEmpty)
            GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: services.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10.w,
                mainAxisSpacing: 8.h,
                mainAxisExtent: 40.h,
              ),
              itemBuilder: (context, index) {
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 6.h,
                  ),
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
                          services[index].getName(context),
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
                );
              },
            )
          else
            Text(
              context.translate(LocalizationKeys.servicesAndFacilities),
              style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}
