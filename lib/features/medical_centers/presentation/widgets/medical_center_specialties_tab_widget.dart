import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_profile_model.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_specialty_row_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// "التخصصات المتاحة": search field and the center's specialties.
class MedicalCenterSpecialtiesTabWidget extends StatefulWidget {
  final List<MedicalCenterProfileSpecialtyModel> specialties;

  const MedicalCenterSpecialtiesTabWidget({
    super.key,
    required this.specialties,
  });

  @override
  State<MedicalCenterSpecialtiesTabWidget> createState() =>
      _MedicalCenterSpecialtiesTabWidgetState();
}

class _MedicalCenterSpecialtiesTabWidgetState
    extends State<MedicalCenterSpecialtiesTabWidget> {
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
    final filtered = widget.specialties
        .where((s) => q.isEmpty || s.name.toLowerCase().contains(q))
        .toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.translate(LocalizationKeys.availableSpecialties),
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
            hintText: context.translate(LocalizationKeys.searchSpecialtyHint),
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
                context.translate(LocalizationKeys.noSpecialtiesFound),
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
              itemBuilder: (context, index) => MedicalCenterSpecialtyRowWidget(
                name: filtered[index].name,
                iconUrl: filtered[index].iconUrl,
              ),
            ),
        ],
      ),
    );
  }
}
