import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/hospital_details/data/models/hospital_profile_response_model.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_badges_widget.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_profile_tabs_widget.dart';
import 'package:app_health/features/widgets/app_contact_actions_widget.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class HospitalDetailsHeaderWidget extends StatelessWidget {
  final HospitalProfileModel hospital;
  final bool isFavorite;
  final int activeTab;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBackTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onMessageTap;
  final ValueChanged<int> onTabSelected;

  const HospitalDetailsHeaderWidget({
    super.key,
    required this.hospital,
    required this.isFavorite,
    required this.activeTab,
    required this.onFavoriteTap,
    required this.onBackTap,
    this.onCallTap,
    this.onMessageTap,
    required this.onTabSelected,
  });

  Widget _buildCoverImage() {
    final cover = hospital.coverUrl?.trim();
    if (cover != null && cover.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: cover,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 240.h,
        placeholder: (_, __) => _buildCoverPlaceholder(),
        errorWidget: (_, __, ___) => _buildCoverPlaceholder(),
      );
    }
    return _buildCoverPlaceholder();
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      width: double.infinity,
      height: 240.h,
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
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

  Widget _buildLogoAvatar() {
    final logo = hospital.logoUrl?.trim();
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
            ? CachedNetworkImage(
                imageUrl: logo,
                fit: BoxFit.cover,
                placeholder: (_, __) => _buildLogoFallback(),
                errorWidget: (_, __, ___) => _buildLogoFallback(),
              )
            : _buildLogoFallback(),
      ),
    );
  }

  Widget _buildLogoFallback() {
    return Container(
      color: AppColors.white,
      padding: EdgeInsets.all(10.r),
      child: SvgPicture.asset(AppAssetPaths.clinicIcon, fit: BoxFit.contain),
    );
  }

  Widget _buildCircleButton({
    required VoidCallback onTap,
    required IconData icon,
  }) {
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
    final distanceText = hospital.formattedDistance.isNotEmpty
        ? ' · ${context.translate(LocalizationKeys.distanceKmAway).replaceAll('{distance}', hospital.formattedDistance)}'
        : '';

    final locationLine1 = [
      if (hospital.areaName.isNotEmpty) hospital.areaName,
      if (hospital.governorateName.isNotEmpty) hospital.governorateName,
    ].join('، ');

    final ratingStyle = TextStyle(
      fontSize: 14.sp,
      height: 24 / 14,
      color: AppColors.hospitalTextPrimary,
    );

    return Column(
      children: [
        // Cover image with top buttons and overlapping logo
        Stack(
          clipBehavior: Clip.none,
          children: [
            _buildCoverImage(),

            // Top contrast so the translucent buttons stay readable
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

            // Back & favorite buttons
            Positioned(
              top: MediaQuery.paddingOf(context).top + 10.h,
              left: 12.w,
              right: 12.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCircleButton(
                    onTap: onBackTap,
                    // chevron_left mirrors itself in RTL, giving "›".
                    icon: Icons.chevron_left_rounded,
                  ),
                  _buildCircleButton(
                    onTap: onFavoriteTap,
                    icon: isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                ],
              ),
            ),

            // Rounded white sheet overlapping the cover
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

            // Overlapping logo
            PositionedDirectional(
              bottom: -5.h,
              start: 20.w,
              child: _buildLogoAvatar(),
            ),
          ],
        ),

        // Hospital info & actions
        Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 17.h),

              Text(
                hospital.name,
                style: TextStyle(
                  fontSize: 20.sp,
                  height: 32 / 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.hospitalTextPrimary,
                ),
              ),
              SizedBox(height: 12.h),

              AppRatingWidget(
                ratingAverage: hospital.ratingAverage,
                totalReviews: hospital.totalReviews,
                ratingStyle: ratingStyle,
                reviewsStyle: ratingStyle,
              ),
              SizedBox(height: 12.h),

              HospitalBadgesWidget(
                acceptsInsurance: hospital.acceptsPatientInsurance,
                workingHoursStatus: hospital.workingHoursStatus,
                specialtiesLabel: hospital.specialtiesCountLabel,
                specialtiesCount: hospital.specialtiesCount,
              ),
              SizedBox(height: 12.h),

              // Location row
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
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
                        if (locationLine1.isNotEmpty)
                          Text(
                            locationLine1,
                            style: TextStyle(
                              fontSize: 14.sp,
                              height: 24 / 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                        if (hospital.address.isNotEmpty)
                          Text(
                            '${hospital.address}$distanceText',
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 20 / 12,
                              color: AppColors.labelSubtitle,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 20.r,
                    color: AppColors.hospitalTextPrimary,
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              // اتصال / مراسلة
              AppContactActionsWidget(
                phoneNumber: hospital.phone,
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
                  context.translate(LocalizationKeys.aboutHospital),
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
