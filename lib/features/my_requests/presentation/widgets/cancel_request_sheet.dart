import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "إلغاء الطلب؟" confirmation. Resolves to `true` when cancellation is
/// confirmed.
class CancelRequestSheet extends StatelessWidget {
  final String orderNumber;

  const CancelRequestSheet({super.key, required this.orderNumber});

  static Future<bool?> show(
    BuildContext context, {
    required String orderNumber,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => CancelRequestSheet(orderNumber: orderNumber),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 16.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                context.translate(LocalizationKeys.cancelRequestTitle),
                style: TextStyle(
                  fontSize: 20.sp,
                  height: 32 / 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.hospitalTextPrimary,
                ),
              ),
            ),
            SizedBox(height: 20.h),
            RequestReferenceCard(orderNumber: orderNumber),
            SizedBox(height: 20.h),
            Text(
              context.translate(LocalizationKeys.cancelRequestMessage),
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                color: AppColors.labelSubtitle,
              ),
            ),
            SizedBox(height: 20.h),
            RequestPillButton(
              title: context.translate(LocalizationKeys.confirmCancellation),
              color: AppColors.requestDanger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            SizedBox(height: 12.h),
            RequestPillButton(
              title: context.translate(LocalizationKeys.keepRequest),
              outlined: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
