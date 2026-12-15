import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/pharmacies_list/data/models/pharmacy_model.dart';
import 'package:app_health/features/widgets/app_favorite_button.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/features/widgets/location_distance_widget.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PharmacyCardWidget extends StatelessWidget {
  final PharmacyModel pharmacy;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onTap;

  const PharmacyCardWidget({
    super.key,
    required this.pharmacy,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  Widget _buildLogo() {
    final logo = pharmacy.logoUrl?.trim();
    return Container(
      width: 82.r,
      height: 82.r,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15.r),
        child: logo != null && logo.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: logo,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildLogoPlaceholder(),
                errorWidget: (context, url, error) => _buildLogoPlaceholder(),
              )
            : _buildLogoPlaceholder(),
      ),
    );
  }

  Widget _buildLogoPlaceholder() {
    return Container(
      color: AppColors.hospitalBrandTint,
      alignment: Alignment.center,
      child: SvgPicture.asset(
        AppAssetPaths.clinicIcon,
        width: 36.r,
        height: 36.r,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildChip({required Color color, required Widget child}) {
    return Container(
      height: 32.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasBranch =
        pharmacy.branchName != null && pharmacy.branchName!.trim().isNotEmpty;
    final hasWorkingHours =
        pharmacy.workingHoursStatus.isNotEmpty ||
        pharmacy.isTwentyFourHours ||
        pharmacy.isOpenNow;
    final hoursText = pharmacy.workingHoursStatus.isNotEmpty
        ? pharmacy.workingHoursStatus
        : (pharmacy.isTwentyFourHours
              ? context.translate(LocalizationKeys.open24Hours)
              : context.translate(LocalizationKeys.openNow));

    final ratingStyle = TextStyle(
      fontSize: 12.sp,
      height: 20 / 12,
      fontWeight: FontWeight.w500,
      color: AppColors.hospitalTextPrimary,
    );

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(32.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(32.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(32.r),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: EdgeInsets.all(16.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo (right in RTL) + identity + favorite (left in RTL)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLogo(),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            pharmacy.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18.sp,
                              height: 30 / 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                          if (hasBranch) ...[
                            SizedBox(height: 4.h),
                            Text(
                              pharmacy.branchName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                height: 24 / 14,
                                color: AppColors.labelSubtitle,
                              ),
                            ),
                          ],
                          SizedBox(height: 4.h),
                          AppRatingWidget(
                            ratingAverage: pharmacy.ratingAverage,
                            totalReviews: pharmacy.totalReviews,
                            ratingStyle: ratingStyle,
                            reviewsStyle: ratingStyle,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    AppFavoriteButton(
                      isFavorite: isFavorite,
                      onTap: onFavoriteTap,
                      size: 44,
                      iconSize: 24,
                      borderColor: null,
                      backgroundColor: AppColors.white,
                      inactiveColor: AppColors.hospitalTextPrimary,
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                LocationDistanceWidget(
                  address: pharmacy.address,
                  formattedDistance: pharmacy.formattedDistance,
                  iconSize: 24,
                  iconColor: AppColors.hospitalTextPrimary,
                  textStyle: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    color: AppColors.labelSubtitle,
                  ),
                ),

                if (hasWorkingHours || pharmacy.acceptsPatientInsurance) ...[
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (hasWorkingHours)
                        _buildChip(
                          color: AppColors.hospitalBrandTint,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 16.r,
                                color: AppColors.pharmacyHoursChipText,
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                hoursText,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  height: 20 / 12,
                                  color: AppColors.pharmacyHoursChipText,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      if (pharmacy.acceptsPatientInsurance)
                        _buildChip(
                          color: AppColors.lightBlue,
                          child: Text(
                            context.translate(
                              LocalizationKeys.acceptsInsurance,
                            ),
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 20 / 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.emergencyBadgeText,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
