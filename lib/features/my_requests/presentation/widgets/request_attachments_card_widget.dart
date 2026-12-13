import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/my_requests/data/models/request_details_response_model.dart';
import 'package:app_health/flavor_config/app_config_utils.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Attached prescription images and/or the typed order details.
class RequestAttachmentsCardWidget extends StatelessWidget {
  final List<RequestAttachmentModel> attachments;
  final String? attachmentsLabel;
  final String? orderDetails;

  const RequestAttachmentsCardWidget({
    super.key,
    required this.attachments,
    this.attachmentsLabel,
    this.orderDetails,
  });

  static String resolveUrl(String url) {
    if (url.startsWith('http')) return url;
    return '${AppConfigUtils.baseUrl}${url.startsWith('/') ? '' : '/'}$url';
  }

  @override
  Widget build(BuildContext context) {
    final String details = orderDetails?.trim() ?? '';
    if (attachments.isEmpty && details.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        if (attachments.isNotEmpty) _buildAttachments(context),
        if (attachments.isNotEmpty && details.isNotEmpty)
          SizedBox(height: 12.h),
        if (details.isNotEmpty) _buildOrderDetails(context, details),
      ],
    );
  }

  Widget _buildAttachments(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.requestAttachmentBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.attachedPrescription),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              fontWeight: FontWeight.w500,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          if ((attachmentsLabel ?? '').isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              attachmentsLabel!,
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                color: AppColors.labelSubtitle,
              ),
            ),
          ],
          SizedBox(height: 12.h),
          LayoutBuilder(
            builder: (context, constraints) {
              final double gap = 12.w;
              final double tileWidth = (constraints.maxWidth - gap) / 2;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final attachment in attachments)
                    SizedBox(
                      width: tileWidth,
                      height: 116.h,
                      child: _AttachmentTile(attachment: attachment),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetails(BuildContext context, String details) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.orderDetailsTitle),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              fontWeight: FontWeight.w500,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            details,
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachmentTile extends StatelessWidget {
  final RequestAttachmentModel attachment;

  const _AttachmentTile({required this.attachment});

  void _preview(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(16.r),
        child: GestureDetector(
          onTap: () => Navigator.of(dialogContext).pop(),
          child: InteractiveViewer(
            child: AppCachedNetworkImage(
              imageUrl: RequestAttachmentsCardWidget.resolveUrl(attachment.url),
              useAuthHeaders: true,
              boxFit: BoxFit.contain,
              borderRadius: 16.r,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.requestAttachmentTileBg,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: attachment.isImage ? () => _preview(context) : null,
        borderRadius: BorderRadius.circular(14.r),
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: Center(
          child: Container(
            width: 72.w,
            height: 100.h,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(13.r),
              border: Border.all(color: AppColors.sliderInactiveTrack),
            ),
            child: attachment.isImage
                ? AppCachedNetworkImage(
                    imageUrl: RequestAttachmentsCardWidget.resolveUrl(
                      attachment.url,
                    ),
                    useAuthHeaders: true,
                    boxFit: BoxFit.cover,
                    width: 72.w,
                    height: 100.h,
                  )
                : Icon(
                    Icons.description_outlined,
                    size: 32.r,
                    color: AppColors.chatBrandText,
                  ),
          ),
        ),
      ),
    );
  }
}
