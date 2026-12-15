import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_model.dart';
import 'package:app_health/features/widgets/app_status_badges_widget.dart';
import 'package:app_health/features/widgets/app_favorite_button.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';

/// "Provider Cover Card": cover image, translucent favorite button,
/// overlapping logo, rating, name, address and status badges.
class MedicalCenterCardWidget extends StatelessWidget {
  final MedicalCenterModel center;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onTap;

  const MedicalCenterCardWidget({
    super.key,
    required this.center,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  Widget _coverPlaceholder() {
    return Container(
      width: double.infinity,
      height: 132.h,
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
          size: 48.r,
          color: AppColors.colorPrimary.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _logoPlaceholder() {
    return SvgPicture.asset(
      AppAssetPaths.clinicIcon,
      width: 74.r,
      height: 74.r,
      fit: BoxFit.cover,
    );
  }

  @override
  Widget build(BuildContext context) {
    final secondaryText = TextStyle(
      fontSize: 12.sp,
      height: 20 / 12,
      fontWeight: FontWeight.w500,
      color: AppColors.labelSubtitle,
    );
    final cover = center.coverUrl?.trim();
    final logo = center.logoUrl?.trim();
    final addressLine = [
      if (center.address.isNotEmpty) center.address,
      if (center.distanceLabel.isNotEmpty) center.distanceLabel,
    ].join(' · ');

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23.r),
        child: InkWell(
          onTap: onTap,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16.r),
                    ),
                    child: SizedBox(
                      height: 132.h,
                      width: double.infinity,
                      child: cover != null && cover.isNotEmpty
                          ? AppCachedNetworkImage(
                              imageUrl: cover,
                              width: double.infinity,
                              height: 132.h,
                              boxFit: BoxFit.cover,
                              errorPlaceholder: _coverPlaceholder(),
                            )
                          : _coverPlaceholder(),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 28.h,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: AppRatingWidget(
                              ratingAverage: center.ratingAverage,
                              totalReviews: center.totalReviews,
                              ratingStyle: secondaryText,
                              reviewsStyle: secondaryText,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          center.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18.sp,
                            height: 30 / 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.hospitalTextPrimary,
                          ),
                        ),
                        if (addressLine.isNotEmpty) ...[
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 16.r,
                                color: AppColors.textMuted,
                              ),
                              SizedBox(width: 4.w),
                              Expanded(
                                child: Text(
                                  addressLine,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: secondaryText.copyWith(
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        SizedBox(height: 8.h),
                        AppStatusBadgesWidget(
                          acceptsInsurance: center.acceptsInsurance,
                          workingHoursStatus: center.openStatusLabel,
                          specialtiesLabel: center.specialtiesCountLabel,
                          specialtiesCount: center.specialtiesCount,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              PositionedDirectional(
                top: 12.h,
                end: 12.w,
                child: AppFavoriteButton.translucent(
                  isFavorite: isFavorite,
                  onTap: onFavoriteTap,
                  backgroundColor: AppColors.white.withValues(alpha: 0.5),
                  borderColor: null,
                ),
              ),
              PositionedDirectional(
                top: 92.h,
                start: 12.w,
                child: Container(
                  width: 82.r,
                  height: 82.r,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.white,
                    border: Border.all(color: AppColors.white, width: 4),
                  ),
                  child: ClipOval(
                    child: logo != null && logo.isNotEmpty
                        ? AppCachedNetworkImage(
                            imageUrl: logo,
                            width: 74.r,
                            height: 74.r,
                            boxFit: BoxFit.cover,
                            errorPlaceholder: _logoPlaceholder(),
                          )
                        : _logoPlaceholder(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
