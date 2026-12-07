import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctor_filter_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmergencyDoctorSortBottomSheetWidget extends StatefulWidget {
  final EmergencyDoctorSort initialSort;
  final ValueChanged<EmergencyDoctorSort> onApply;

  const EmergencyDoctorSortBottomSheetWidget({
    super.key,
    required this.initialSort,
    required this.onApply,
  });

  static Future<void> show({
    required BuildContext context,
    required EmergencyDoctorSort currentSort,
    required ValueChanged<EmergencyDoctorSort> onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.modalBottomSheetBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) => EmergencyDoctorSortBottomSheetWidget(
        initialSort: currentSort,
        onApply: onApply,
      ),
    );
  }

  @override
  State<EmergencyDoctorSortBottomSheetWidget> createState() =>
      _EmergencyDoctorSortBottomSheetWidgetState();
}

class _EmergencyDoctorSortBottomSheetWidgetState
    extends State<EmergencyDoctorSortBottomSheetWidget> {
  late EmergencyDoctorSort _selectedSort = widget.initialSort;

  String _label(EmergencyDoctorSort sort) => context.translate(switch (sort) {
    EmergencyDoctorSort.suggested => LocalizationKeys.suggested,
    EmergencyDoctorSort.highestRated => LocalizationKeys.highestRated,
    EmergencyDoctorSort.mostReviewed => LocalizationKeys.mostReviewed,
  });

  Widget _buildOption(EmergencyDoctorSort sort) {
    final bool isSelected = _selectedSort == sort;
    return InkWell(
      onTap: () => setState(() => _selectedSort = sort),
      borderRadius: BorderRadius.circular(26.r),
      child: Container(
        height: 52.h,
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.colorSecondary.withValues(alpha: 0.3)
              : AppColors.white,
          borderRadius: BorderRadius.circular(26.r),
          border: Border.all(
            color: isSelected ? AppColors.colorPrimary : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            if (sort == EmergencyDoctorSort.highestRated) ...[
              Icon(Icons.star_rounded, color: AppColors.starFilled, size: 22.r),
              SizedBox(width: 10.w),
            ],
            Expanded(
              child: Text(
                _label(sort),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: AppColors.textHeader,
                ),
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: isSelected
                  ? AppColors.colorPrimary
                  : AppColors.bottomSheetDragHandle,
              size: 22.r,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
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
              context.translate(LocalizationKeys.sortEmergencyDoctors),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.buttonBlackTextColor,
              ),
            ),
            SizedBox(height: 18.h),
            for (final sort in EmergencyDoctorSort.values) _buildOption(sort),
            AppElevatedButton.withTitle(
              title: context.translate(LocalizationKeys.applySorting),
              color: AppColors.colorPrimary,
              onPressed: () {
                Navigator.of(context).pop();
                widget.onApply(_selectedSort);
              },
            ),
          ],
        ),
      ),
    );
  }
}
