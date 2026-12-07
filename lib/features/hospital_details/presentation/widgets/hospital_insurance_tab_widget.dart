import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class HospitalInsuranceTabWidget extends StatelessWidget {
  final List<InsuranceCompanyModel> insuranceCompanies;

  const HospitalInsuranceTabWidget({
    super.key,
    required this.insuranceCompanies,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title: "شركات التأمين المقبولة"
          Text(
            context.translate(LocalizationKeys.acceptedInsuranceCompanies),
            style: TextStyle(
              fontSize: 16.sp,
              height: 26 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 12.h),

          if (insuranceCompanies.isEmpty)
            Container(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              alignment: Alignment.center,
              child: Text(
                context.translate(LocalizationKeys.noAcceptedInsurance),
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: insuranceCompanies.length,
              separatorBuilder: (_, __) => SizedBox(height: 12.h),
              itemBuilder: (context, index) {
                final company = insuranceCompanies[index];
                final logo = company.logoUrl?.trim();

                return Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(24.r),
                    border: Border.all(
                      color: AppColors.borderLight,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Logo Container
                      Container(
                        width: 64.r,
                        height: 64.r,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: logo != null && logo.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: logo,
                                  fit: BoxFit.contain,
                                  placeholder: (_, __) =>
                                      _buildLogoFallback(company.nameAr),
                                  errorWidget: (_, __, ___) =>
                                      _buildLogoFallback(company.nameAr),
                                )
                              : _buildLogoFallback(company.nameAr),
                        ),
                      ),
                      // Text Info (Arabic & English name)
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              company.nameAr,
                              style: TextStyle(
                                fontSize: 16.sp,
                                height: 26 / 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.hospitalTextPrimary,
                              ),
                            ),
                            if (company.nameEn.isNotEmpty) ...[
                              SizedBox(height: 4.h),
                              Text(
                                company.nameEn,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  height: 20 / 12,
                                  color: AppColors.labelSubtitle,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Widget _buildLogoFallback(String name) {
    final initial = name.isNotEmpty ? name[0] : '';
    return Container(
      color: AppColors.lightBlue,
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 18.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.colorPrimary,
        ),
      ),
    );
  }
}
