import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_profile_tabs_widget.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';
import 'package:app_health/features/widgets/app_status_badges_widget.dart';
import 'package:app_health/features/widgets/app_contact_actions_widget.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Cover (240px) with back/favorite buttons and the overlapping logo, followed
/// by name, rating, badges, location and the profile tabs.
class MedicalCenterDetailsHeaderWidget extends StatelessWidget {
  final MedicalCenterModel center;
  final bool isFavorite;
  final int activeTab;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBackTap;
  final ValueChanged<int> onTabSelected;

  /// The medical centers API has no phone number and no chat target yet, so
  /// the screen leaves these null and the buttons do nothing until it does.
  final VoidCallback? onCallTap;
  final VoidCallback? onMessageTap;

  const MedicalCenterDetailsHeaderWidget({
    super.key,
    required this.center,
    required this.isFavorite,
    required this.activeTab,
    required this.onFavoriteTap,
    required this.onBackTap,
    required this.onTabSelected,
    this.onCallTap,
    this.onMessageTap,
  });

  Widget _coverPlaceholder() {
    return Container(
      width: double.infinity,
      height: 240.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.colorSecondary.withValues(alpha: 0.4),
            AppColors.lightBlue.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.apartment_rounded,
          size: 64.r,
          color: AppColors.colorPrimary.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _logoFallback() {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(10.r),
      child: SvgPicture.asset(AppAssetPaths.clinicIcon, fit: BoxFit.contain),
    );
  }

  Widget _buildLogo() {
    final logo = center.logoUrl?.trim();
    return Container(
      width: 72.r,
      height: 72.r,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.white,
        border: Border.all(color: AppColors.white, width: 4),
      ),
      child: ClipOval(
        child: logo != null && logo.isNotEmpty
            ? AppCachedNetworkImage(
                imageUrl: logo,
                boxFit: BoxFit.cover,
                errorPlaceholder: _logoFallback(),
              )
            : _logoFallback(),
      ),
    );
  }

  Widget _circleButton({required VoidCallback onTap, required IconData icon}) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.5),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24.r, color: AppColors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cover = center.coverUrl?.trim();
    final addressLine = [
      if (center.address.isNotEmpty) center.address,
      if (center.distanceLabel.isNotEmpty) center.distanceLabel,
    ].join(' · ');
    final ratingStyle = TextStyle(
      fontSize: 14.sp,
      height: 24 / 14,
      color: AppColors.hospitalTextPrimary,
    );

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            cover != null && cover.isNotEmpty
                ? AppCachedNetworkImage(
                    imageUrl: cover,
                    width: double.infinity,
                    height: 240.h,
                    boxFit: BoxFit.cover,
                    errorPlaceholder: _coverPlaceholder(),
                  )
                : _coverPlaceholder(),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 120.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.25),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 10.h,
              left: 12.w,
              right: 12.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // chevron_left mirrors itself in RTL, giving "›".
                  _circleButton(
                    onTap: onBackTap,
                    icon: Icons.chevron_left_rounded,
                  ),
                  _circleButton(
                    onTap: onFavoriteTap,
                    icon: isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 31.h,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24.r),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: -5.h,
              start: 20.w,
              child: _buildLogo(),
            ),
          ],
        ),
        Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 17.h),
              Text(
                center.name,
                style: TextStyle(
                  fontSize: 20.sp,
                  height: 32 / 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.hospitalTextPrimary,
                ),
              ),
              SizedBox(height: 12.h),
              AppRatingWidget(
                ratingAverage: center.ratingAverage,
                totalReviews: center.totalReviews,
                ratingStyle: ratingStyle,
                reviewsStyle: ratingStyle,
              ),
              SizedBox(height: 12.h),
              AppStatusBadgesWidget(
                acceptsInsurance: center.acceptsInsurance,
                workingHoursStatus: center.openStatusLabel,
                specialtiesLabel: center.specialtiesCountLabel,
                specialtiesCount: center.specialtiesCount,
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 24.r,
                    color: AppColors.hospitalTextPrimary,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (center.locationLine.isNotEmpty)
                          Text(
                            center.locationLine,
                            style: TextStyle(
                              fontSize: 14.sp,
                              height: 24 / 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                        if (addressLine.isNotEmpty)
                          Text(
                            addressLine,
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 20 / 12,
                              color: AppColors.labelSubtitle,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              AppContactActionsWidget(
                onCall: onCallTap,
                onMessage: onMessageTap,
                borderWidth: 1,
                borderRadius: 999,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              SizedBox(height: 16.h),
              HospitalProfileTabsWidget(
                tabs: [
                  context.translate(LocalizationKeys.specialties),
                  context.translate(LocalizationKeys.insurance),
                  context.translate(LocalizationKeys.aboutTheCenterTab),
                ],
                selectedIndex: activeTab,
                onTabSelected: onTabSelected,
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ],
    );
  }
}
