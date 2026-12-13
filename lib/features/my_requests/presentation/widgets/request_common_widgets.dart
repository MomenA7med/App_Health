import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';

/// Small rounded status label ("وصل ردّان", "بانتظار الردود"...).
class RequestStatusChip extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Widget? trailing;

  const RequestStatusChip({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.trailing,
  });

  /// Colors used on the request details screen.
  factory RequestStatusChip.forDetails(RequestStatus status, String label) {
    switch (status) {
      case RequestStatus.hasReplies:
      case RequestStatus.confirmed:
        return RequestStatusChip(
          label: label,
          backgroundColor: AppColors.requestSuccessBg,
          textColor: AppColors.requestSuccessText,
        );
      case RequestStatus.pendingReplies:
        return RequestStatusChip(
          label: label,
          backgroundColor: AppColors.pendingWarningBg,
          textColor: AppColors.pendingWarningText,
        );
      case RequestStatus.cancelled:
        return RequestStatusChip(
          label: label,
          backgroundColor: AppColors.cardBackground,
          textColor: AppColors.labelSubtitle,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                fontWeight: FontWeight.w500,
                color: textColor,
              ),
            ),
          ),
          if (trailing != null) ...[SizedBox(width: 6.w), trailing!],
        ],
      ),
    );
  }
}

/// "رقم الطلب  RX-20481" card.
class RequestReferenceCard extends StatelessWidget {
  final String orderNumber;

  const RequestReferenceCard({super.key, required this.orderNumber});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.requestReferenceBorder),
      ),
      child: Row(
        children: [
          Text(
            context.translate(LocalizationKeys.orderNumber),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
          const Spacer(),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              orderNumber,
              style: TextStyle(
                fontSize: 14.sp,
                height: 24 / 14,
                fontWeight: FontWeight.w500,
                color: AppColors.chatBrandText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pharmacy / lab logo on the brand tint, falling back to an icon.
class RequestProviderLogo extends StatelessWidget {
  final String? url;
  final double size;
  final double radius;

  const RequestProviderLogo({
    super.key,
    required this.url,
    this.size = 56,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final String logo = url?.trim() ?? '';
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: AppColors.hospitalBrandTint,
        borderRadius: BorderRadius.circular(radius.r),
      ),
      clipBehavior: Clip.antiAlias,
      child: logo.isEmpty
          ? Icon(
              Icons.local_pharmacy_outlined,
              size: (size / 2).r,
              color: AppColors.chatBrandText,
            )
          : AppCachedNetworkImage(
              imageUrl: logo,
              width: size.r,
              height: size.r,
              boxFit: BoxFit.cover,
              errorPlaceholder: Icon(
                Icons.local_pharmacy_outlined,
                size: (size / 2).r,
                color: AppColors.chatBrandText,
              ),
            ),
    );
  }
}

/// Full-width pill button used in footers and sheets.
class RequestPillButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final bool outlined;
  final Color? color;
  final bool isLoading;

  const RequestPillButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.outlined = false,
    this.color,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null || isLoading;
    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: outlined
          ? OutlinedButton(
              onPressed: disabled ? null : onPressed,
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                side: const BorderSide(color: AppColors.cardBorder),
                backgroundColor: AppColors.white,
              ),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.chatBrandText,
                ),
              ),
            )
          : AppElevatedButton(
              onPressed: disabled ? null : onPressed,
              shape: const StadiumBorder(),
              color: color ?? AppColors.colorPrimary,
              label: isLoading
                  ? SizedBox(
                      width: 22.r,
                      height: 22.r,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white,
                      ),
                    )
                  : Text(
                      title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.buttonWhiteTextColor,
                      ),
                    ),
            ),
    );
  }
}

/// Footer bar holding one or two pill buttons.
class RequestFooterBar extends StatelessWidget {
  final List<Widget> children;

  const RequestFooterBar({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}
