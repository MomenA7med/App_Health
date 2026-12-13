import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_formatters.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "الأصناف المتاحة" card of a facility reply: availability badge, items
/// with prices and the total.
class RequestReplyItemsCardWidget extends StatelessWidget {
  final RequestReplyModel reply;

  const RequestReplyItemsCardWidget({super.key, required this.reply});

  bool get _isAvailable =>
      reply.replyStatus == TargetReplyStatus.availableFull ||
      reply.replyStatus == TargetReplyStatus.availablePartial;

  @override
  Widget build(BuildContext context) {
    final String intro = (reply.availabilityDetail ?? '').isNotEmpty
        ? reply.availabilityDetail!
        : context.translate(LocalizationKeys.reviewItemsBeforeConfirm);
    final String badge = reply.availabilityBadge.isNotEmpty
        ? reply.availabilityBadge
        : context.translate(LocalizationKeys.replyUnavailable);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.cardBorder),
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(20.r),
          topEnd: Radius.circular(20.r),
          bottomStart: Radius.circular(20.r),
          bottomEnd: Radius.circular(8.r),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.translate(LocalizationKeys.availableItems),
                  style: TextStyle(
                    fontSize: 16.sp,
                    height: 26 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.hospitalTextPrimary,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: RequestStatusChip(
                  label: badge,
                  backgroundColor: _isAvailable
                      ? AppColors.requestSuccessBg
                      : AppColors.pendingWarningBg,
                  textColor: _isAvailable
                      ? AppColors.requestSuccessText
                      : AppColors.pendingWarningText,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            intro,
            style: TextStyle(
              fontSize: 12.sp,
              height: 20 / 12,
              color: AppColors.labelSubtitle,
            ),
          ),
          SizedBox(height: 10.h),
          for (int i = 0; i < reply.items.length; i++) ...[
            if (i > 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                child: const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.cardBorder,
                ),
              ),
            _buildItemRow(context, reply.items[i]),
          ],
          SizedBox(height: 10.h),
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: AppColors.requestTotalBarBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Text(
                  context.translate(LocalizationKeys.totalLabel),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.chatBrandText,
                  ),
                ),
                const Spacer(),
                Text(
                  formatRequestAmount(
                    context,
                    reply.totalAmount,
                    reply.currencyLabel,
                  ),
                  style: TextStyle(
                    fontSize: 16.sp,
                    height: 26 / 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.chatBrandText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(BuildContext context, RequestReplyItemModel item) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: TextStyle(
                  fontSize: 14.sp,
                  height: 24 / 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.hospitalTextPrimary,
                ),
              ),
              if (item.unitOrQuantityLabel.isNotEmpty)
                Text(
                  item.unitOrQuantityLabel,
                  style: TextStyle(
                    fontSize: 11.sp,
                    height: 18 / 11,
                    color: AppColors.chatMutedText,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Text(
          formatRequestAmount(context, item.lineTotal, reply.currencyLabel),
          style: TextStyle(
            fontSize: 14.sp,
            height: 24 / 14,
            fontWeight: FontWeight.w500,
            color: AppColors.chatBrandText,
          ),
        ),
      ],
    );
  }
}
