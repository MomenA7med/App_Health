import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Delivery checkbox; when enabled a full-address field is shown.
class RequestDeliveryCardWidget extends StatelessWidget {
  final bool isDelivery;
  final ValueChanged<bool> onChanged;
  final TextEditingController addressController;
  final bool showAddressError;

  const RequestDeliveryCardWidget({
    super.key,
    required this.isDelivery,
    required this.onChanged,
    required this.addressController,
    this.showAddressError = false,
  });

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16.r),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => onChanged(!isDelivery),
            borderRadius: BorderRadius.circular(8.r),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: Row(
              children: [
                SizedBox(
                  width: 24.r,
                  height: 24.r,
                  child: Checkbox(
                    value: isDelivery,
                    onChanged: (value) => onChanged(value ?? false),
                    activeColor: AppColors.colorPrimary,
                    side: const BorderSide(color: AppColors.checkboxBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    context.translate(LocalizationKeys.deliveryOption),
                    style: TextStyle(
                      fontSize: 14.sp,
                      height: 24 / 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.hospitalTextPrimary,
                    ),
                  ),
                ),
                Icon(
                  Icons.delivery_dining_outlined,
                  size: 24.r,
                  color: AppColors.chatBrandText,
                ),
              ],
            ),
          ),
          if (isDelivery) ...[
            SizedBox(height: 12.h),
            Text(
              context.translate(LocalizationKeys.deliveryAddress),
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                fontWeight: FontWeight.w500,
                color: AppColors.labelSubtitle,
              ),
            ),
            SizedBox(height: 6.h),
            TextField(
              controller: addressController,
              minLines: 2,
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.hospitalTextPrimary,
              ),
              decoration: InputDecoration(
                hintText: context.translate(
                  LocalizationKeys.deliveryAddressHint,
                ),
                hintStyle: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.chatMutedText,
                ),
                errorText: showAddressError
                    ? context.translate(
                        LocalizationKeys.deliveryAddressRequired,
                      )
                    : null,
                filled: true,
                fillColor: AppColors.cardBackground,
                contentPadding: EdgeInsets.all(14.r),
                border: _border(AppColors.cardBorder),
                enabledBorder: _border(AppColors.cardBorder),
                focusedBorder: _border(AppColors.colorPrimary),
                errorBorder: _border(AppColors.requestDanger),
                focusedErrorBorder: _border(AppColors.requestDanger),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
