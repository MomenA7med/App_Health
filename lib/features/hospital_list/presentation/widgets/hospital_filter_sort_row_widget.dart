import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/res/app_asset_paths.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Sort pill (fixed 174px) followed by the filter pill, both 44px high.
class HospitalFilterSortRowWidget extends StatelessWidget {
  final VoidCallback onFilterTap;
  final VoidCallback onSortTap;
  final String sortLabel;
  final bool hasActiveFilter;
  final int activeFiltersCount;

  const HospitalFilterSortRowWidget({
    super.key,
    required this.onFilterTap,
    required this.onSortTap,
    required this.sortLabel,
    this.hasActiveFilter = false,
    this.activeFiltersCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final filterColor = hasActiveFilter
        ? AppColors.white
        : AppColors.chatBrandText;

    return SizedBox(
      height: 44.h,
      child: Row(
        children: [
          Expanded(
            child: _Pill(
              onTap: onFilterTap,
              backgroundColor: hasActiveFilter
                  ? AppColors.colorPrimary
                  : AppColors.colorSecondary,
              borderColor: AppColors.colorPrimary,
              children: [
                SvgPicture.asset(
                  AppAssetPaths.filterIcon,
                  width: 24.r,
                  height: 24.r,
                  colorFilter: ColorFilter.mode(filterColor, BlendMode.srcIn),
                ),
                SizedBox(width: 8.w),
                Text(
                  context.translate(LocalizationKeys.filter),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    fontWeight: FontWeight.w500,
                    color: filterColor,
                  ),
                ),
                if (hasActiveFilter && activeFiltersCount > 0) ...[
                  SizedBox(width: 6.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$activeFiltersCount',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.colorPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          SizedBox(
            width: 174.w,
            child: _Pill(
              onTap: onSortTap,
              backgroundColor: AppColors.hospitalSurfaceMuted,
              borderColor: AppColors.cardBorder,
              children: [
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 24.r,
                  color: AppColors.hospitalTextPrimary,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    sortLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      height: 24 / 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.hospitalTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color borderColor;
  final List<Widget> children;

  const _Pill({
    required this.onTap,
    required this.backgroundColor,
    required this.borderColor,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 44.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: children,
        ),
      ),
    );
  }
}
