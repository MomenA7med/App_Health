import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/addresses/data/models/user_address_model.dart';
import 'package:app_health/features/addresses/presentation/widgets/choose_address_bottom_sheet.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class LocationFilterSelectorWidget extends StatefulWidget {
  final String locationMode; // 'area' or 'saved'
  final ValueChanged<String> onLocationModeChanged;
  final List<GovernorateModel> governorates;
  final String? selectedGovernorateId;
  final String? selectedGovernorateName;
  final String? selectedAreaId;
  final String? selectedAreaName;
  final void Function(String? id, String? name) onGovernorateChanged;
  final void Function(String? id, String? name) onAreaChanged;
  final void Function(String? govId, String? areaId)? onSavedAddressSelected;

  /// Saved address to show in the "عنوان محفوظ" card. When null the widget
  /// shows the last address picked from the sheet during this screen.
  final UserAddressModel? selectedSavedAddress;

  /// Called with the full address picked from the addresses sheet.
  final ValueChanged<UserAddressModel>? onSavedAddressChanged;

  const LocationFilterSelectorWidget({
    super.key,
    required this.locationMode,
    required this.onLocationModeChanged,
    required this.governorates,
    this.selectedGovernorateId,
    this.selectedGovernorateName,
    this.selectedAreaId,
    this.selectedAreaName,
    required this.onGovernorateChanged,
    required this.onAreaChanged,
    this.onSavedAddressSelected,
    this.selectedSavedAddress,
    this.onSavedAddressChanged,
  });

  @override
  State<LocationFilterSelectorWidget> createState() =>
      _LocationFilterSelectorWidgetState();
}

class _LocationFilterSelectorWidgetState
    extends State<LocationFilterSelectorWidget> {
  UserAddressModel? _pickedAddress;

  String get locationMode => widget.locationMode;
  ValueChanged<String> get onLocationModeChanged =>
      widget.onLocationModeChanged;
  List<GovernorateModel> get governorates => widget.governorates;
  String? get selectedGovernorateId => widget.selectedGovernorateId;
  String? get selectedGovernorateName => widget.selectedGovernorateName;
  String? get selectedAreaId => widget.selectedAreaId;
  String? get selectedAreaName => widget.selectedAreaName;
  void Function(String? id, String? name) get onGovernorateChanged =>
      widget.onGovernorateChanged;
  void Function(String? id, String? name) get onAreaChanged =>
      widget.onAreaChanged;

  GovernorateModel? get _currentGovernorate {
    if (governorates.isEmpty) return null;
    final matches = governorates.where(
      (g) =>
          (selectedGovernorateId != null && g.id == selectedGovernorateId) ||
          (selectedGovernorateName != null &&
              g.name == selectedGovernorateName),
    );
    return matches.isNotEmpty ? matches.first : null;
  }

  List<AreaModel> get _currentAreas => _currentGovernorate?.areas ?? [];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title: "طريقة تحديد الموقع"
        Text(
          context.translate(LocalizationKeys.locationMethod),
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        SizedBox(height: 12.h),

        // Tabs: تحديد المنطقة | عنوان محفوظ
        _buildTabs(context),
        SizedBox(height: 12.h),

        // Content: Side-by-side Dropdowns or Saved Address Card
        if (locationMode == 'area')
          _buildDropdownsRow(context)
        else
          _buildSavedAddressCard(context),
      ],
    );
  }

  Widget _buildTabs(BuildContext context) {
    final bool isAreaSelected = locationMode == 'area';

    return Container(
      height: 48.h,
      padding: EdgeInsets.all(4.r),
      decoration: BoxDecoration(
        color: AppColors.tabBackground,
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Row(
        children: [
          // Tab 1: تحديد المنطقة
          Expanded(
            child: InkWell(
              onTap: () => onLocationModeChanged('area'),
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                decoration: BoxDecoration(
                  color: isAreaSelected ? AppColors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: isAreaSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  context.translate(LocalizationKeys.selectArea),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: isAreaSelected
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: isAreaSelected
                        ? AppColors.colorPrimary
                        : AppColors.textBody,
                  ),
                ),
              ),
            ),
          ),
          // Tab 2: عنوان محفوظ
          Expanded(
            child: InkWell(
              onTap: () => onLocationModeChanged('saved'),
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              borderRadius: BorderRadius.circular(20.r),
              child: Container(
                decoration: BoxDecoration(
                  color: !isAreaSelected ? AppColors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: !isAreaSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  context.translate(LocalizationKeys.savedAddress),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: !isAreaSelected
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: !isAreaSelected
                        ? AppColors.colorPrimary
                        : AppColors.textBody,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownsRow(BuildContext context) {
    final curGov = _currentGovernorate;
    final validGovId = curGov?.id;

    final curAreas = _currentAreas;
    final validAreaMatch = curAreas.where(
      (a) =>
          (selectedAreaId != null && a.id == selectedAreaId) ||
          (selectedAreaName != null && a.name == selectedAreaName),
    );
    final validAreaId = validAreaMatch.isNotEmpty
        ? validAreaMatch.first.id
        : null;

    return Row(
      children: [
        // Governorate Dropdown (المحافظة)
        Expanded(
          child: _buildDropdownField<String>(
            label: context.translate(LocalizationKeys.governorate),
            hintText: context.translate(LocalizationKeys.governorate),
            currentValue: validGovId,
            items: governorates.map((gov) {
              return DropdownMenuItem<String>(
                value: gov.id,
                child: Text(
                  gov.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              );
            }).toList(),
            onChanged: (newGovId) {
              if (newGovId == null) {
                onGovernorateChanged(null, null);
                onAreaChanged(null, null);
                return;
              }
              final matches = governorates.where((g) => g.id == newGovId);
              if (matches.isNotEmpty) {
                final gov = matches.first;
                onGovernorateChanged(gov.id, gov.name);
                onAreaChanged(null, null);
              }
            },
          ),
        ),
        SizedBox(width: 12.w),

        // Area Dropdown (المنطقة)
        Expanded(
          child: _buildDropdownField<String>(
            label: context.translate(LocalizationKeys.area),
            hintText: context.translate(LocalizationKeys.area),
            currentValue: validAreaId,
            items: curAreas.map((area) {
              return DropdownMenuItem<String>(
                value: area.id,
                child: Text(
                  area.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              );
            }).toList(),
            onChanged: (newAreaId) {
              if (newAreaId == null) {
                onAreaChanged(null, null);
                return;
              }
              final matches = curAreas.where((a) => a.id == newAreaId);
              if (matches.isNotEmpty) {
                final area = matches.first;
                onAreaChanged(area.id, area.name);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    String? hintText,
    required List<DropdownMenuItem<T>> items,
    required T? currentValue,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textBody,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2.h),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              isExpanded: true,
              value: currentValue,
              hint: hintText != null
                  ? Text(
                      hintText,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textBody,
                      ),
                    )
                  : null,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.textBody,
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  bool _isHomeAddress(UserAddressModel address) {
    final name = address.addressName.toLowerCase().trim();
    return name.contains('منزل') ||
        name.contains('بيت') ||
        name.contains('home');
  }

  /// "المنطقة، المحافظة" using the names returned by the API, falling back
  /// to the governorates list and then to the detailed address.
  String _addressSubtitle(UserAddressModel address) {
    String govName = '';
    String areaName = '';
    if (address.governorateId.isNotEmpty) {
      govName = address.governorate;
      areaName = address.area;
    } else {
      for (final gov in governorates) {
        if (gov.id == address.governorate) {
          govName = gov.name;
          for (final area in gov.areas) {
            if (area.id == address.area) areaName = area.name;
          }
        }
      }
    }
    final parts = [
      if (areaName.isNotEmpty) areaName,
      if (govName.isNotEmpty) govName,
    ];
    if (parts.isNotEmpty) return parts.join('، ');
    return address.detailedAddress;
  }

  Future<void> _pickAddress() async {
    final address = await ChooseAddressBottomSheet.show(
      context: context,
      currentSelectedAddress: widget.selectedSavedAddress ?? _pickedAddress,
    );
    if (address == null || !mounted) return;
    setState(() => _pickedAddress = address);
    widget.onSavedAddressChanged?.call(address);
    widget.onSavedAddressSelected?.call(
      address.effectiveGovernorateId,
      address.effectiveAreaId,
    );
  }

  Widget _buildSavedAddressCard(BuildContext context) {
    final address = widget.selectedSavedAddress ?? _pickedAddress;

    final title = address == null
        ? context.translate(LocalizationKeys.chooseAddress)
        : (address.addressName.isNotEmpty
              ? address.addressName
              : context.translate(LocalizationKeys.savedAddress));
    final subtitle = address == null
        ? context.translate(LocalizationKeys.fromAddressesOrCurrentLocation)
        : _addressSubtitle(address);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _pickAddress,
      child: Container(
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            // Icon badge (right in RTL)
            Container(
              width: 36.r,
              height: 36.r,
              decoration: const BoxDecoration(
                color: AppColors.hospitalBrandTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                address != null && _isHomeAddress(address)
                    ? Icons.home_outlined
                    : Icons.location_on_outlined,
                color: AppColors.hospitalTextPrimary,
                size: 24.r,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16.sp,
                      height: 26 / 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.hospitalTextPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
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
            // "تغيير" / "اختيار" action (left in RTL)
            Text(
              context.translate(
                address == null
                    ? LocalizationKeys.selectAction
                    : LocalizationKeys.change,
              ),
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
