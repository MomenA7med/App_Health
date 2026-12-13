import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/addresses/data/models/user_address_model.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class SavedAddressItemWidget extends StatelessWidget {
  final UserAddressModel address;
  final bool isSelected;
  final List<GovernorateModel> governorates;
  final VoidCallback onTap;

  const SavedAddressItemWidget({
    super.key,
    required this.address,
    required this.isSelected,
    required this.onTap,
    this.governorates = const [],
  });

  String _buildSubtitle() {
    String govName = '';
    String areaName = '';

    for (final gov in governorates) {
      if (gov.id == address.effectiveGovernorateId) {
        govName = gov.name;
        for (final a in gov.areas) {
          if (a.id == address.effectiveAreaId) {
            areaName = a.name;
            break;
          }
        }
        break;
      }
    }

    // The API also returns the display names directly.
    if (govName.isEmpty && address.governorateId.isNotEmpty) {
      govName = address.governorate;
      areaName = address.area;
    }

    if (areaName.isNotEmpty && govName.isNotEmpty) {
      return '$areaName، $govName';
    } else if (govName.isNotEmpty) {
      return govName;
    } else if (address.detailedAddress.isNotEmpty) {
      return address.detailedAddress;
    }
    return '';
  }

  bool _isHomeAddress() {
    final name = address.addressName.toLowerCase().trim();
    return name.contains('منزل') ||
        name.contains('بيت') ||
        name.contains('home');
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _buildSubtitle();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.colorSecondary
              : AppColors.cardBackground,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isSelected ? AppColors.colorPrimary : AppColors.cardBorder,
          ),
        ),
        child: Row(
          children: [
            // Icon Badge on the start (RTL right)
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.hospitalBrandTint,
              ),
              alignment: Alignment.center,
              child: Icon(
                _isHomeAddress()
                    ? Icons.home_outlined
                    : Icons.location_on_outlined,
                size: 24.r,
                color: AppColors.hospitalTextPrimary,
              ),
            ),
            SizedBox(width: 12.w),

            // Address Details in the middle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    address.addressName.isNotEmpty
                        ? address.addressName
                        : context.translate(LocalizationKeys.savedAddress),
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 26 / 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.hospitalTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty) ...[
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        height: 20 / 12,
                        color: AppColors.labelSubtitle,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: 12.w),

            // Action on the end (RTL left)
            Text(
              context.translate(LocalizationKeys.selectAction),
              style: TextStyle(
                fontSize: 12.sp,
                height: 20 / 12,
                fontWeight: FontWeight.w500,
                color: AppColors.chatBrandText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

