import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_favorite_button.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmergencyDoctorCardWidget extends StatelessWidget {
  final EmergencyDoctorModel doctor;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onCallTap;
  final VoidCallback? onTap;

  const EmergencyDoctorCardWidget({
    super.key,
    required this.doctor,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onCallTap,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAvatar(),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doctor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.buttonBlackTextColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        doctor.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.labelSubtitle,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      // Shrinks instead of overflowing with large text.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AppRatingWidget(
                          ratingAverage: doctor.ratingAverage,
                          totalReviews: doctor.totalReviews,
                          starSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                AppFavoriteButton(isFavorite: isFavorite, onTap: onFavoriteTap),
              ],
            ),
            SizedBox(height: 12.h),
            Wrap(
              spacing: 12.w,
              runSpacing: 8.h,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (doctor.isAvailableNow) _buildAvailableBadge(context),
                if (doctor.consultationChannel?.isInAppVideo ?? false)
                  _buildIconLabel(
                    Icons.videocam_outlined,
                    context.translate(LocalizationKeys.inAppVideo),
                    AppColors.labelSubtitle,
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            AppElevatedButton.withTitle(
              title: context.translate(LocalizationKeys.callNow),
              color: AppColors.colorPrimary,
              onPressed: doctor.isAvailableNow ? onCallTap : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final String url = doctor.avatarUrl?.trim() ?? '';
    final Widget placeholder = Container(
      width: 68.r,
      height: 68.r,
      color: AppColors.colorSecondary,
      child: Icon(
        Icons.person_outline_rounded,
        color: AppColors.colorPrimary,
        size: 32.r,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: url.isEmpty
          ? placeholder
          : CachedNetworkImage(
              imageUrl: url,
              width: 68.r,
              height: 68.r,
              fit: BoxFit.cover,
              placeholder: (context, url) => placeholder,
              errorWidget: (context, url, error) => placeholder,
            ),
    );
  }

  Widget _buildAvailableBadge(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.colorSecondary,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: _buildIconLabel(
        Icons.access_time_rounded,
        context.translate(LocalizationKeys.availableNow),
        AppColors.textSecondaryColor,
      ),
    );
  }

  Widget _buildIconLabel(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18.r, color: color),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}
