import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_profile_model.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_service_row_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// "التخصصات المتاحة": search field and the center's services.
class OpticalCenterServicesTabWidget extends StatefulWidget {
  final List<OpticalCenterProfileServiceModel> services;

  const OpticalCenterServicesTabWidget({super.key, required this.services});

  @override
  State<OpticalCenterServicesTabWidget> createState() =>
      _OpticalCenterServicesTabWidgetState();
}

class _OpticalCenterServicesTabWidgetState
    extends State<OpticalCenterServicesTabWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = widget.services
        .where((s) => q.isEmpty || s.name.toLowerCase().contains(q))
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.availableServices),
            style: TextStyle(
              fontSize: 16.sp,
              height: 26 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.hospitalTextPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          HospitalSearchBarWidget(
            controller: _searchController,
            hintText: context.translate(LocalizationKeys.searchServiceHint),
            hintColor: AppColors.labelSubtitle,
            debounceDuration: Duration.zero,
            onChanged: (value) => setState(() => _query = value),
          ),
          SizedBox(height: 12.h),
          if (filtered.isEmpty)
            Container(
              padding: EdgeInsets.symmetric(vertical: 40.h),
              alignment: Alignment.center,
              child: Text(
                context.translate(LocalizationKeys.noServicesFound),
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
              itemCount: filtered.length,
              separatorBuilder: (_, _) => SizedBox(height: 8.h),
              itemBuilder: (context, index) => OpticalCenterServiceRowWidget(
                name: filtered[index].name,
                iconUrl: filtered[index].iconUrl,
              ),
            ),
        ],
      ),
    );
  }
}
