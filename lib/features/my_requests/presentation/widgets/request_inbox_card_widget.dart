import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/my_requests/data/models/my_requests_response_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_formatters.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One request in the "طلباتي" list.
class RequestInboxCardWidget extends StatelessWidget {
  final RequestInboxItemModel request;
  final VoidCallback onTap;

  const RequestInboxCardWidget({
    super.key,
    required this.request,
    required this.onTap,
  });

  String _typeLabel(BuildContext context) {
    if (request.requestTypeLabel.isNotEmpty) return request.requestTypeLabel;
    switch (request.requestType) {
      case RequestType.prescription:
        return context.translate(LocalizationKeys.prescriptionRequest);
      case RequestType.labTest:
        return context.translate(LocalizationKeys.labRequest);
      case RequestType.radiologyScan:
        return context.translate(LocalizationKeys.radiologyRequest);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasNewReplies =
        request.status == RequestStatus.hasReplies ||
        request.status == RequestStatus.confirmed;

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Material(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18.r),
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.fromLTRB(15.w, 13.h, 15.w, 14.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44.r,
                      height: 44.r,
                      decoration: BoxDecoration(
                        color: AppColors.pharmacyChipBg,
                        borderRadius: BorderRadius.circular(13.r),
                      ),
                      child: Icon(
                        Icons.description_outlined,
                        size: 24.r,
                        color: AppColors.chatBrandText,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _typeLabel(context),
                            style: TextStyle(
                              fontSize: 16.sp,
                              height: 26 / 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                          Text(
                            request.targetsLabel,
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 20 / 12,
                              color: AppColors.labelSubtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        request.orderNumber,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.chatBrandText,
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  child: const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.cardBorder,
                  ),
                ),
                Row(
                  children: [
                    Flexible(
                      child: RequestStatusChip(
                        label: request.statusLabel,
                        backgroundColor: hasNewReplies
                            ? AppColors.requestSuccessBg
                            : AppColors.cardBackground,
                        textColor: hasNewReplies
                            ? AppColors.requestSuccessText
                            : AppColors.labelSubtitle,
                        trailing: hasNewReplies
                            ? Icon(
                                Icons.check_rounded,
                                size: 16.r,
                                color: AppColors.requestSuccessText,
                              )
                            : null,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Flexible(
                      child: Text(
                        formatRequestDate(context, request.createdAt),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 20 / 12,
                          color: AppColors.labelSubtitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
