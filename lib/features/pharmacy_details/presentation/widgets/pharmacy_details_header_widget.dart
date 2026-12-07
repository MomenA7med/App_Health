import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/pharmacy_details/data/models/pharmacy_profile_response_model.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_profile_tabs_widget.dart';
import 'package:app_health/features/widgets/app_contact_actions_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PharmacyDetailsHeaderWidget extends StatelessWidget {
  final PharmacyProfileModel pharmacy;
  final bool isFavorite;
  final int activeTab;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBackTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onMessageTap;
  final ValueChanged<int> onTabSelected;

  const PharmacyDetailsHeaderWidget({
    super.key,
    required this.pharmacy,
    required this.isFavorite,
    required this.activeTab,
    required this.onFavoriteTap,
    required this.onBackTap,
    this.onCallTap,
    this.onMessageTap,
    required this.onTabSelected,
  });

  Widget _buildHeroImage() {
    final image = (pharmacy.coverUrl?.trim().isNotEmpty == true)
        ? pharmacy.coverUrl!.trim()
        : (pharmacy.logoUrl?.trim().isNotEmpty == true)
            ? pharmacy.logoUrl!.trim()
            : null;

    if (image != null) {
      return CachedNetworkImage(
        imageUrl: image,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 300.h,
        placeholder: (_, __) => _buildHeroPlaceholder(),
        errorWidget: (_, __, ___) => _buildHeroPlaceholder(),
      );
    }
    return _buildHeroPlaceholder();
  }

  Widget _buildHeroPlaceholder() {
    return Container(
      width: double.infinity,
      height: 300.h,
      decoration: BoxDecoration(
        color: AppColors.suffixIcon,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.suffixIcon,
            AppColors.colorPrimary,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.local_pharmacy_rounded,
          size: 72.r,
          color: AppColors.white.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _buildCircleButton({
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 24.r, color: AppColors.white),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      width: 110.w,
      height: 32.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12.sp,
          height: 20 / 12,
          fontWeight: FontWeight.w500,
          color: AppColors.emergencyBadgeText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final distanceText = pharmacy.formattedDistance.isNotEmpty
        ? context
            .translate(LocalizationKeys.distanceKmAway)
            .replaceAll('{distance}', pharmacy.formattedDistance)
        : '';

    final statusText = pharmacy.isOpenNow
        ? context.translate(LocalizationKeys.openNow)
        : pharmacy.isTwentyFourHours
            ? context.translate(LocalizationKeys.open24Hours)
            : pharmacy.workingHoursStatus;

    final areaLine = pharmacy.areaName.isNotEmpty
        ? '${pharmacy.areaName}، ${pharmacy.governorateName}'
        : pharmacy.address;

    return Column(
      children: [
        // Hero: logo/cover, top buttons, name & rating
        Stack(
          clipBehavior: Clip.none,
          children: [
            SizedBox(
              height: 300.h,
              width: double.infinity,
              child: _buildHeroImage(),
            ),

            // Bottom gradient for the name / rating readability
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 143.h,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
            ),

            // Back (right in RTL) & favorite (left in RTL)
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

            // Rounded white sheet overlapping the hero
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 31.h,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(32.r),
                  ),
                ),
              ),
            ),

            // Name (right) and rating (left) above the sheet
            Positioned(
              left: 24.w,
              right: 24.w,
              bottom: 31.h + 8.h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      pharmacy.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20.sp,
                        height: 32 / 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 20.r,
                        color: AppColors.badgeYellow,
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        pharmacy.totalReviews > 0
                            ? '${pharmacy.ratingAverage.toStringAsFixed(1)}  (${pharmacy.totalReviews} ${context.translate(LocalizationKeys.reviews)})'
                            : pharmacy.ratingAverage.toStringAsFixed(1),
                        style: TextStyle(
                          fontSize: 14.sp,
                          height: 24 / 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        // Profile content
        Container(
          color: AppColors.white,
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),

              // Status badges (centered, 110px each)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (statusText.isNotEmpty)
                    _buildBadge(statusText, AppColors.pharmacyOpenBadgeBg),
                  if (statusText.isNotEmpty && pharmacy.acceptsPatientInsurance)
                    SizedBox(width: 4.w),
                  if (pharmacy.acceptsPatientInsurance)
                    _buildBadge(
                      context.translate(LocalizationKeys.acceptsInsurance),
                      AppColors.lightBlue,
                    ),
                ],
              ),
              SizedBox(height: 4.h),

              // Location row
              ConstrainedBox(
                constraints: BoxConstraints(minHeight: 48.h),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 24.r,
                      color: AppColors.hospitalTextPrimary,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            areaLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.sp,
                              height: 24 / 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                          Text(
                            distanceText.isNotEmpty
                                ? '${pharmacy.address} · $distanceText'
                                : pharmacy.address,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 20 / 12,
                              color: AppColors.pharmacyLinkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Icon(
                      Icons.chevron_left_rounded, // mirrors to "›" in RTL
                      size: 24.r,
                      color: AppColors.hospitalTextPrimary,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              // Call & message
              AppContactActionsWidget(
                phoneNumber: pharmacy.phone,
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
                  context.translate(LocalizationKeys.aboutPharmacy),
                  context.translate(LocalizationKeys.branches),
                  context.translate(LocalizationKeys.insurance),
                ],
                selectedIndex: activeTab,
                onTabSelected: onTabSelected,
                fontSize: 12,
                showContainerBorder: false,
              ),
              SizedBox(height: 20.h),
            ],
          ),
        ),
      ],
    );
  }
}
