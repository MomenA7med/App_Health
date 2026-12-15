import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/medical_centers/data/datasources/medical_centers_api_manager.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_filter_model.dart';
import 'package:app_health/features/medical_centers/data/models/medical_center_specialty_model.dart';
import 'package:app_health/features/medical_centers/data/repository/medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';
import 'package:app_health/features/medical_specialties/data/models/medical_specialties_response_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_filter_dropdown_widget.dart';
import 'package:app_health/features/widgets/location_filter_selector_widget.dart';
import 'package:app_health/features/widgets/medical_specialty_filter_dropdown_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Filter screen: location (governorate/area or saved address), specialty and
/// insurance company.
class MedicalCentersFilterScreen extends BaseStatefulScreenWidget {
  final MedicalCenterFilterModel currentFilter;
  final BaseMedicalCentersRepository? repository;

  const MedicalCentersFilterScreen({
    super.key,
    required this.currentFilter,
    this.repository,
  });

  static Future<MedicalCenterFilterModel?> open({
    required BuildContext context,
    required MedicalCenterFilterModel currentFilter,
    BaseMedicalCentersRepository? repository,
  }) {
    return Navigator.of(context).push<MedicalCenterFilterModel>(
      MaterialPageRoute(
        builder: (_) => MedicalCentersFilterScreen(
          currentFilter: currentFilter,
          repository: repository,
        ),
      ),
    );
  }

  @override
  BaseScreenState<MedicalCentersFilterScreen> baseScreenCreateState() =>
      _MedicalCentersFilterScreenState();
}

class _MedicalCentersFilterScreenState
    extends BaseScreenState<MedicalCentersFilterScreen> {
  late BaseMedicalCentersRepository _repository;

  late String _locationMode;
  String? _governorate;
  String? _governorateId;
  String? _area;
  String? _areaId;
  String? _specialty;
  String? _specialtyId;
  String? _insurance;
  String? _insuranceId;

  List<GovernorateModel> _governorates = [];
  List<MedicalSpecialtyModel> _specialties = [];
  List<InsuranceCompanyModel> _insuranceCompanies = [];

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        MedicalCentersRepository(
          MedicalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    final f = widget.currentFilter;
    _locationMode = f.locationMode;
    _governorate = f.governorate;
    _governorateId = f.governorateId;
    _area = f.area;
    _areaId = f.areaId;
    _specialty = f.specialty;
    _specialtyId = f.specialtyId;
    _insurance = f.insuranceCompany;
    _insuranceId = f.insuranceCompanyId;
    _fetchLookups();
  }

  Future<void> _fetchLookups() async {
    final results = await Future.wait<Object?>([
      _repository
          .getGovernoratesApi()
          .then<Object?>((v) => v)
          .catchError((_) => null),
      _repository
          .getInsuranceCompaniesApi()
          .then<Object?>((v) => v)
          .catchError((_) => null),
      _repository
          .getSpecialtiesApi(null)
          .then<Object?>((v) => v)
          .catchError((_) => null),
    ]);
    if (!mounted) return;

    final gov = results[0] as GovernoratesResponseModel?;
    final ins = results[1] as InsuranceCompaniesResponseModel?;
    final spec = results[2] as MedicalCenterSpecialtiesResponseModel?;

    setState(() {
      if (gov != null) _governorates = gov.data;
      if (ins != null) _insuranceCompanies = ins.data;
      if (spec != null) {
        // The dropdown widget works with the shared specialty model; "الكل" is
        // represented by the dropdown's own "all specialties" entry.
        _specialties = spec.data
            .where((s) => !s.isAll)
            .map(
              (s) => MedicalSpecialtyModel(
                id: s.id,
                nameAr: s.name,
                nameEn: s.nameEn,
                descriptionAr: '',
                descriptionEn: '',
                imageUrl: s.iconUrl ?? '',
                displayOrder: 0,
              ),
            )
            .toList();
      }
    });
  }

  void _clearAll() {
    setState(() {
      _locationMode = 'area';
      _governorate = _governorateId = _area = _areaId = null;
      _specialty = _specialtyId = null;
      _insurance = _insuranceId = null;
    });
  }

  void _apply() {
    final saved = _locationMode == 'saved';
    Navigator.of(context).pop(
      widget.currentFilter.copyWith(
        locationMode: _locationMode,
        governorate: saved ? null : _governorate,
        governorateId: saved ? null : _governorateId,
        area: saved ? null : _area,
        areaId: saved ? null : _areaId,
        specialty: _specialty,
        specialtyId: _specialtyId,
        insuranceCompany: _insurance,
        insuranceCompanyId: _insuranceId,
        clearGovernorate: saved || _governorateId == null,
        clearArea: saved || _areaId == null,
        clearSpecialty: _specialtyId == null,
        clearInsurance: _insuranceId == null,
      ),
    );
  }

  Widget _buildInsuranceDropdown() {
    final hasValid = _insuranceCompanies.any((c) => c.id == _insuranceId);
    final items = <DropdownMenuItem<String?>>[
      DropdownMenuItem<String?>(
        value: '',
        child: Text(
          context.translate(LocalizationKeys.noInsurance),
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.textBody,
          ),
        ),
      ),
      ..._insuranceCompanies.map((company) {
        final name = company.nameAr.isNotEmpty
            ? company.nameAr
            : company.nameEn;
        return DropdownMenuItem<String?>(
          value: company.id,
          child: Row(
            children: [
              if (company.logoUrl != null && company.logoUrl!.isNotEmpty) ...[
                SizedBox(
                  width: 24.r,
                  height: 24.r,
                  child: AppCachedNetworkImage(
                    imageUrl: company.logoUrl!,
                    borderRadius: 6.r,
                    boxFit: BoxFit.cover,
                  ),
                ),
                SizedBox(width: 8.w),
              ],
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    ];

    return AppFilterDropdownWidget<String?>(
      value: hasValid ? _insuranceId : null,
      hintText: context.translate(LocalizationKeys.chooseInsuranceCompany),
      items: items,
      onChanged: (id) {
        setState(() {
          if (id == null || id.isEmpty) {
            _insuranceId = _insurance = null;
          } else {
            _insuranceId = id;
            final c = _insuranceCompanies.firstWhere((c) => c.id == id);
            _insurance = c.nameAr.isNotEmpty ? c.nameAr : c.nameEn;
          }
        });
      },
    );
  }

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        showLocation: false,
        screenTitle: context.translate(LocalizationKeys.filterResults),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            context.translate(
                              LocalizationKeys.chooseWhatSuitsYou,
                            ),
                            style: TextStyle(
                              fontSize: 18.sp,
                              height: 30 / 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.hospitalTextPrimary,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _clearAll,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            context.translate(LocalizationKeys.clearAll),
                            style: TextStyle(
                              fontSize: 14.sp,
                              height: 24 / 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.chatBrandText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    LocationFilterSelectorWidget(
                      locationMode: _locationMode,
                      onLocationModeChanged: (mode) =>
                          setState(() => _locationMode = mode),
                      governorates: _governorates,
                      selectedGovernorateId: _governorateId,
                      selectedGovernorateName: _governorate,
                      selectedAreaId: _areaId,
                      selectedAreaName: _area,
                      onGovernorateChanged: (id, name) => setState(() {
                        _governorateId = id;
                        _governorate = name;
                        _areaId = null;
                        _area = null;
                      }),
                      onAreaChanged: (id, name) => setState(() {
                        _areaId = id;
                        _area = name;
                      }),
                      onSavedAddressSelected: (govId, areaId) => setState(() {
                        _governorateId = govId;
                        _areaId = areaId;
                      }),
                    ),
                    SizedBox(height: 20.h),
                    MedicalSpecialtyFilterDropdownWidget(
                      showDividerAbove: true,
                      specialties: _specialties,
                      selectedSpecialtyId: _specialtyId,
                      onSpecialtyChanged: (id, name) => setState(() {
                        _specialtyId = id;
                        _specialty = name;
                      }),
                    ),
                    SizedBox(height: 20.h),
                    const Divider(color: AppColors.borderSubtle, thickness: 1),
                    SizedBox(height: 16.h),
                    Text(
                      context.translate(LocalizationKeys.healthInsurance),
                      style: TextStyle(
                        fontSize: 16.sp,
                        height: 26 / 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.hospitalTextPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    _buildInsuranceDropdown(),
                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: AppElevatedButton.withTitle(
                  title: context.translate(LocalizationKeys.showResults),
                  textColor: AppColors.buttonWhiteTextColor,
                  color: AppColors.colorPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                  shape: const StadiumBorder(),
                  onPressed: _apply,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
