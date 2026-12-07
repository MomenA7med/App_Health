import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/pharmacies_list/data/models/pharmacy_filter_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PharmacySortBottomSheetWidget extends StatefulWidget {
  final PharmacySortOption initialSort;
  final ValueChanged<PharmacySortOption> onApply;

  const PharmacySortBottomSheetWidget({
    super.key,
    required this.initialSort,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    required PharmacySortOption currentSort,
    required ValueChanged<PharmacySortOption> onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => PharmacySortBottomSheetWidget(
        initialSort: currentSort,
        onApply: onApply,
      ),
    );
  }

  @override
  State<PharmacySortBottomSheetWidget> createState() =>
      _PharmacySortBottomSheetWidgetState();
}

class _PharmacySortBottomSheetWidgetState
    extends State<PharmacySortBottomSheetWidget> {
  late PharmacySortOption _selectedSort;

  @override
  void initState() {
    super.initState();
    _selectedSort = widget.initialSort;
  }

  Widget _buildOptionTile({
    required PharmacySortOption option,
    required String title,
    required Widget icon,
  }) {
    final bool isSelected = _selectedSort == option;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        setState(() {
          _selectedSort = option;
        });
      },
      child: Container(
        height: 52.h,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.colorSecondary : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected ? AppColors.colorPrimary : AppColors.cardBorder,
          ),
        ),
        child: Row(
          children: [
            // Radio (right in RTL)
            Container(
              width: 22.r,
              height: 22.r,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
                border: Border.all(
                  color: isSelected
                      ? AppColors.colorPrimary
                      : AppColors.bottomSheetDragHandle,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Container(
                      width: 10.r,
                      height: 10.r,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.colorPrimary,
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 24 / 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.chatBrandText
                      : AppColors.hospitalTextPrimary,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            icon,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: AppColors.bottomSheetDragHandle,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              context.translate(LocalizationKeys.sortPharmacies),
              style: TextStyle(
                fontSize: 20.sp,
                height: 32 / 20,
                fontWeight: FontWeight.w600,
                color: AppColors.hospitalTextPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            _buildOptionTile(
              option: PharmacySortOption.nearest,
              title: context.translate(LocalizationKeys.nearestToYou),
              icon: Icon(
                Icons.location_on_outlined,
                color: AppColors.chatBrandText,
                size: 24.r,
              ),
            ),
            _buildOptionTile(
              option: PharmacySortOption.highestRated,
              title: context.translate(LocalizationKeys.highestRated),
              icon: Icon(
                Icons.star_rounded,
                color: AppColors.badgeYellow,
                size: 24.r,
              ),
            ),
            SizedBox(height: 4.h),
            SizedBox(
              height: 48.h,
              child: AppElevatedButton.withTitle(
                title: context.translate(LocalizationKeys.applySorting),
                textColor: AppColors.buttonWhiteTextColor,
                color: AppColors.colorPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                shape: const StadiumBorder(),
                onPressed: () {
                  widget.onApply(_selectedSort);
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
