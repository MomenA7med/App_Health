import 'package:app_health/core/widgets/base_stateless_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/my_requests/data/models/request_reply_response_model.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_common_widgets.dart';
import 'package:app_health/features/my_requests/presentation/widgets/request_formatters.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// "تم تأكيد طلبك" summary shown after a facility reply is confirmed.
class RequestConfirmedScreen extends BaseStatelessWidget {
  final RequestConfirmationModel confirmation;
  final String? deliveryAddress;

  const RequestConfirmedScreen({
    super.key,
    required this.confirmation,
    this.deliveryAddress,
  });

  static const String routeName = '/request-confirmed';

  static Future<bool?> open(
    BuildContext context, {
    required RequestConfirmationModel confirmation,
    String? deliveryAddress,
  }) {
    return context.push<bool>(
      routeName,
      extra: {'confirmation': confirmation, 'deliveryAddress': deliveryAddress},
    );
  }

  @override
  Widget baseBuild(BuildContext context) {
    final String heading = confirmation.message.isNotEmpty
        ? confirmation.message
        : context.translate(LocalizationKeys.orderConfirmedHeading);

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        screenTitle: context.translate(LocalizationKeys.confirmOrder),
        onBackTap: () => context.pop(true),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
                child: Column(
                  children: [
                    Container(
                      width: 88.r,
                      height: 88.r,
                      decoration: const BoxDecoration(
                        color: AppColors.hospitalBrandTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 44.r,
                        color: AppColors.chatBrandText,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      heading,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24.sp,
                        height: 38 / 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.hospitalTextPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      context.translate(LocalizationKeys.orderConfirmedMessage),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        height: 24 / 14,
                        color: AppColors.labelSubtitle,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _buildSummary(context),
                    if ((deliveryAddress ?? '').isNotEmpty) ...[
                      SizedBox(height: 16.h),
                      _buildDelivery(context),
                    ],
                    SizedBox(height: 16.h),
                    _buildTotal(context),
                  ],
                ),
              ),
            ),
            RequestFooterBar(
              children: [
                RequestPillButton(
                  title: context.translate(LocalizationKeys.backToMyRequests),
                  onPressed: () => context.pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              RequestProviderLogo(
                url: confirmation.logoUrl,
                size: 40,
                radius: 10,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      confirmation.entityName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        height: 26 / 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.hospitalTextPrimary,
                      ),
                    ),
                    if (confirmation.branchName.isNotEmpty)
                      Text(
                        confirmation.branchName,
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
                  confirmation.orderNumber,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 20 / 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.chatBrandText,
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.cardBorder,
            ),
          ),
          for (final item in confirmation.confirmedItems)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: Row(
                children: [
                  Text(
                    '${item.quantity}×',
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 20 / 12,
                      color: AppColors.chatBrandText,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 20 / 12,
                        color: AppColors.hospitalTextPrimary,
                      ),
                    ),
                  ),
                  Text(
                    formatRequestAmount(
                      context,
                      item.lineTotal,
                      confirmation.currencyLabel,
                    ),
                    style: TextStyle(
                      fontSize: 12.sp,
                      height: 20 / 12,
                      color: AppColors.labelSubtitle,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDelivery(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.deliveryAddressTitle),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              fontWeight: FontWeight.w500,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            deliveryAddress!,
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

  Widget _buildTotal(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          Text(
            context.translate(LocalizationKeys.orderTotal),
            style: TextStyle(
              fontSize: 14.sp,
              height: 24 / 14,
              color: AppColors.labelSubtitle,
            ),
          ),
          const Spacer(),
          Text(
            formatRequestAmount(
              context,
              confirmation.totalAmount,
              confirmation.currencyLabel,
            ),
            style: TextStyle(
              fontSize: 16.sp,
              height: 26 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
