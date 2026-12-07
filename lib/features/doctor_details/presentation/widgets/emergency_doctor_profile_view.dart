import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/doctor_details/data/models/doctor_profile_response_model.dart';
import 'package:app_health/features/doctor_details/presentation/bloc/doctor_details_state.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_reviews_tab_widget.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

/// Doctor profile as shown when opened from the emergency doctors list.
class EmergencyDoctorProfileView extends StatelessWidget {
  final DoctorDetailsLoadedState state;
  final EmergencyDoctorModel emergencyDoctor;
  final VoidCallback onBackTap;
  final VoidCallback onFavoriteTap;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onStartCall;

  const EmergencyDoctorProfileView({
    super.key,
    required this.state,
    required this.emergencyDoctor,
    required this.onBackTap,
    required this.onFavoriteTap,
    required this.onTabChanged,
    required this.onStartCall,
  });

  DoctorProfileModel get _doctor => state.doctor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Header(
                  doctor: _doctor,
                  fallbackImageUrl:
                      emergencyDoctor.coverUrl ?? emergencyDoctor.avatarUrl,
                  isFavorite: state.isFavorite,
                  onBackTap: onBackTap,
                  onFavoriteTap: onFavoriteTap,
                ),
                // The white card overlaps the bottom of the photo.
                Transform.translate(
                  offset: Offset(0, -31.h),
                  child: _buildContent(context),
                ),
              ],
            ),
          ),
        ),
        _buildFooter(context),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4.w,
            runSpacing: 4.h,
            children: [
              // Same threshold as the regular doctor profile.
              if (_doctor.ratingAverage >= 4.5)
                _Badge(
                  label: context.translate(LocalizationKeys.topRated),
                  color: AppColors.emergencyTopRatedBg,
                ),
              if (emergencyDoctor.isAvailableNow)
                _Badge(
                  label: context.translate(LocalizationKeys.availableNow),
                  color: AppColors.lightBlue,
                ),
            ],
          ),
          SizedBox(height: 4.h),
          _buildVideoConsultation(context),
          SizedBox(height: 16.h),
          _Tabs(activeTab: state.activeTab, onTabChanged: onTabChanged),
          SizedBox(height: 16.h),
          if (state.activeTab == 0)
            _About(doctor: _doctor)
          else
            DoctorReviewsTabWidget(
              reviews: state.reviews,
              isLoading: state.reviewsLoading,
              error: state.reviewsError,
            ),
        ],
      ),
    );
  }

  Widget _buildVideoConsultation(BuildContext context) {
    return Row(
      children: [
        SvgPicture.asset(AppAssetPaths.videoIcon, width: 20.r, height: 20.r),
        SizedBox(width: 8.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.translate(LocalizationKeys.videoCallInApp),
                style: _style(14, FontWeight.w500, AppColors.textDark, 24),
              ),
              Text(
                context.translate(
                  emergencyDoctor.isAvailableNow
                      ? LocalizationKeys.availableForInstantConsultation
                      : LocalizationKeys.notAvailableNow,
                ),
                style: _style(
                  12,
                  FontWeight.w400,
                  AppColors.emergencyAvailabilityText,
                  20,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: 20.h),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
          child: SizedBox(
            height: 48.h,
            child: AppElevatedButton(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              shape: const StadiumBorder(),
              color: AppColors.colorPrimary,
              onPressed: emergencyDoctor.isAvailableNow ? onStartCall : null,
              label: Text(
                context.translate(LocalizationKeys.startVideoCall),
                style: _style(16, FontWeight.w500, AppColors.white, 26),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _style(
  double size,
  FontWeight weight,
  Color color,
  double lineHeight,
) => TextStyle(
  fontSize: size.sp,
  fontWeight: weight,
  color: color,
  height: lineHeight / size,
);

class _Header extends StatelessWidget {
  final DoctorProfileModel doctor;
  final String? fallbackImageUrl;
  final bool isFavorite;
  final VoidCallback onBackTap;
  final VoidCallback onFavoriteTap;

  const _Header({
    required this.doctor,
    required this.fallbackImageUrl,
    required this.isFavorite,
    required this.onBackTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;
    final String own = doctor.imageUrl?.trim() ?? '';
    final String imageUrl = own.isNotEmpty
        ? own
        : fallbackImageUrl?.trim() ?? '';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        height: topInset + 304.h,
        width: double.infinity,
        color: AppColors.emergencyProfileHeader,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.2,
                child: Image.asset(
                  AppAssetPaths.emergencyDoctorPattern,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned.fill(
              top: topInset,
              child: imageUrl.isEmpty
                  ? _buildPlaceholder()
                  : CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorWidget: (context, url, error) => _buildPlaceholder(),
                    ),
            ),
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
                      AppColors.transparentColor,
                      AppColors.black.withValues(alpha: 0.5),
                    ],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: topInset + 10.h,
              start: 12.w,
              end: 12.w,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PhotoAction(
                    // Mirrors itself in right-to-left layouts.
                    icon: Icons.chevron_left_rounded,
                    onTap: onBackTap,
                  ),
                  _PhotoAction(
                    icon: isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    onTap: onFavoriteTap,
                  ),
                ],
              ),
            ),
            PositionedDirectional(
              start: 12.w,
              end: 12.w,
              bottom: 44.h,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          doctor.name,
                          style: _style(
                            20,
                            FontWeight.w600,
                            AppColors.white,
                            32,
                          ),
                        ),
                        Text(
                          doctor.specializationTitle,
                          style: _style(
                            14,
                            FontWeight.w400,
                            AppColors.white,
                            24,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Shrinks instead of overflowing with large text.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 18.r,
                            color: AppColors.ratingStar,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            '${doctor.ratingAverage.toStringAsFixed(1)}  '
                            '(${doctor.totalReviews} '
                            '${context.translate(LocalizationKeys.ratingsCount)})',
                            style: _style(
                              14,
                              FontWeight.w500,
                              AppColors.white,
                              24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() => Center(
    child: Icon(
      Icons.person_rounded,
      size: 140.r,
      color: AppColors.white.withValues(alpha: 0.7),
    ),
  );
}

class _PhotoAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _PhotoAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white.withValues(alpha: 0.2),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44.r,
          child: Icon(icon, size: 24.r, color: AppColors.white),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 110.w, minHeight: 32.h),
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
      // Hugs the label instead of stretching to the row width.
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: _style(12, FontWeight.w500, AppColors.emergencyBadgeText, 20),
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  final int activeTab;
  final ValueChanged<int> onTabChanged;

  const _Tabs({required this.activeTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      padding: EdgeInsets.all(4.r),
      decoration: const ShapeDecoration(
        color: AppColors.tabBackground,
        shape: StadiumBorder(),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTab(context, 0, LocalizationKeys.aboutDoctor),
          _buildTab(context, 1, LocalizationKeys.ratingsTab),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index, String titleKey) {
    final bool selected = activeTab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTabChanged(index),
        child: Container(
          alignment: Alignment.center,
          decoration: selected
              ? const ShapeDecoration(
                  color: AppColors.white,
                  shape: StadiumBorder(
                    side: BorderSide(color: AppColors.borderLight),
                  ),
                )
              : null,
          child: Text(
            context.translate(titleKey),
            style: _style(
              12,
              FontWeight.w500,
              selected
                  ? AppColors.emergencyTabSelectedText
                  : AppColors.textBody,
              20,
            ),
          ),
        ),
      ),
    );
  }
}

class _About extends StatelessWidget {
  final DoctorProfileModel doctor;

  const _About({required this.doctor});

  @override
  Widget build(BuildContext context) {
    final TextStyle title = _style(16, FontWeight.w600, AppColors.textDark, 26);
    final TextStyle body = _style(14, FontWeight.w400, AppColors.textBody, 24);
    final String about = doctor.aboutText?.trim() ?? '';

    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.translate(LocalizationKeys.aboutTheDoctor),
            style: title,
          ),
          SizedBox(height: 8.h),
          Text(about.isEmpty ? '—' : about, style: body),
          SizedBox(height: 16.h),
          const Divider(height: 1, color: AppColors.borderLight),
          SizedBox(height: 16.h),
          Text(
            context.translate(LocalizationKeys.qualificationsAndExperience),
            style: title,
          ),
          SizedBox(height: 8.h),
          if (doctor.qualifications.isEmpty)
            Text('—', style: body)
          else
            for (final String qualification in doctor.qualifications)
              Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: Text(qualification, style: body),
              ),
        ],
      ),
    );
  }
}
