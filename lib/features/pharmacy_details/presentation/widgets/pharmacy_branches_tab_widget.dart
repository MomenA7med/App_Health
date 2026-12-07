import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/pharmacy_details/data/models/pharmacy_branch_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class PharmacyBranchesTabWidget extends StatelessWidget {
  final List<PharmacyBranchModel> branches;

  const PharmacyBranchesTabWidget({
    super.key,
    required this.branches,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.branches),
            style: TextStyle(
              fontSize: 16.sp,
              height: 26 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 12.h),

          if (branches.isEmpty)
            Container(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              alignment: Alignment.center,
              child: Text(
                context.translate(LocalizationKeys.noBranchesInPharmacy),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: branches.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final branch = branches[index];
                return Container(
                  constraints: BoxConstraints(minHeight: 80.h),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.pharmacyIconCardBg,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      // Pin badge (right in RTL)
                      Container(
                        width: 36.r,
                        height: 36.r,
                        decoration: const BoxDecoration(
                          color: AppColors.hospitalBrandTint,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on_outlined,
                          size: 24.r,
                          color: AppColors.hospitalTextPrimary,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              branch.branchName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                height: 24 / 14,
                                fontWeight: FontWeight.w500,
                                color: AppColors.hospitalTextPrimary,
                              ),
                            ),
                            if (branch.address.isNotEmpty)
                              Text(
                                branch.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  height: 20 / 12,
                                  color: AppColors.labelSubtitle,
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        context.translate(LocalizationKeys.view),
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 20 / 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.chatBrandText,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
