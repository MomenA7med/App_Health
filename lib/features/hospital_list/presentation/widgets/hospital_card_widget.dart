import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/features/hospital_list/data/models/hospital_model.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_badges_widget.dart';
import 'package:app_health/features/widgets/app_favorite_button.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/features/widgets/location_distance_widget.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';

class HospitalCardWidget extends StatelessWidget {
  final HospitalModel hospital;
  final bool isFavorite;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onTap;

  const HospitalCardWidget({
    super.key,
    required this.hospital,
    this.isFavorite = false,
    this.onFavoriteTap,
    this.onTap,
  });

  Widget _buildCoverImage() {
    final cover = hospital.coverUrl?.trim();
    if (cover != null && cover.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: cover,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 132.h,
        placeholder: (context, url) => _buildCoverPlaceholder(),
        errorWidget: (context, url, error) => _buildCoverPlaceholder(),
      );
    }
    return _buildCoverPlaceholder();
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      width: double.infinity,
      height: 132.h,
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
          size: 48.r,
          color: AppColors.colorPrimary.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _buildLogoAvatar() {
    final logo = hospital.logoUrl?.trim();
    if (logo != null && logo.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: logo,
        fit: BoxFit.cover,
        width: 74.r,
        height: 74.r,
        placeholder: (context, url) => _buildClinicIconPlaceholder(),
        errorWidget: (context, url, error) => _buildClinicIconPlaceholder(),
      );
    }
    return _buildClinicIconPlaceholder();
  }

  Widget _buildClinicIconPlaceholder() {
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

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.cardBorder, width: 1.0),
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
                  // Cover image
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16.r),
                    ),
                    child: SizedBox(
                      height: 132.h,
                      width: double.infinity,
                      child: _buildCoverImage(),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 16.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Rating (opposite side of the logo)
                        SizedBox(
                          height: 28.h,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: AppRatingWidget(
                              ratingAverage: hospital.ratingAverage,
                              totalReviews: hospital.totalReviews,
                              ratingStyle: secondaryText,
                              reviewsStyle: secondaryText,
                            ),
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          hospital.name,
                          style: TextStyle(
                            fontSize: 18.sp,
                            height: 30 / 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.hospitalTextPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 8.h),
                        LocationDistanceWidget(
                          address: hospital.address,
                          formattedDistance: hospital.formattedDistance,
                          textStyle: secondaryText.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        HospitalBadgesWidget(
                          acceptsInsurance: hospital.acceptsPatientInsurance,
                          workingHoursStatus: hospital.workingHoursStatus,
                          specialtiesLabel: hospital.specialtiesCountLabel,
                          specialtiesCount: hospital.specialtiesCount,
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Favorite button (top start corner of the cover)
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

              // Overlapping circular logo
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
                  child: ClipOval(child: _buildLogoAvatar()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
