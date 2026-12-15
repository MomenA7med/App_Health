import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';

/// 64px specialty row: round icon (first/right side in RTL), name and a
/// chevron. Used by the specialty chooser and the profile specialties tab.
class MedicalCenterSpecialtyRowWidget extends StatelessWidget {
  final String name;
  final String? iconUrl;
  final VoidCallback? onTap;

  const MedicalCenterSpecialtyRowWidget({
    super.key,
    required this.name,
    this.iconUrl,
    this.onTap,
  });

  Widget _buildIcon() {
    final url = iconUrl?.trim();
    final fallback = Icon(
      Icons.medical_services_outlined,
      size: 24.r,
      color: AppColors.chatBrandText,
    );
    if (url == null || url.isEmpty) return fallback;
    return AppCachedNetworkImage(
      imageUrl: url,
      width: 28.r,
      height: 28.r,
      boxFit: BoxFit.contain,
      errorPlaceholder: fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        height: 64.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.hospitalBrandTint,
                shape: BoxShape.circle,
              ),
              child: _buildIcon(),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16.sp,
                  height: 26 / 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.hospitalTextPrimary,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            // chevron_right mirrors itself in RTL, giving "‹".
            Icon(
              Icons.chevron_right_rounded,
              size: 24.r,
              color: AppColors.chatBrandText,
            ),
          ],
        ),
      ),
    );
  }
}
