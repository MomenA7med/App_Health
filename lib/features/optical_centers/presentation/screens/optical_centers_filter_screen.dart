import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/doctor_list/data/models/governorate_model.dart';
import 'package:app_health/features/doctor_list/data/models/insurance_company_model.dart';
import 'package:app_health/features/optical_centers/data/datasources/optical_centers_api_manager.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_filter_model.dart';
import 'package:app_health/features/optical_centers/data/models/optical_center_service_model.dart';
import 'package:app_health/features/optical_centers/data/repository/optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_filter_dropdown_widget.dart';
import 'package:app_health/features/widgets/location_filter_selector_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/app_image/app_cached_network_image.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Filter screen: location (governorate/area or saved address), service and
/// insurance company.
class OpticalCentersFilterScreen extends BaseStatefulScreenWidget {
  final OpticalCenterFilterModel currentFilter;
  final BaseOpticalCentersRepository? repository;

  const OpticalCentersFilterScreen({
    super.key,
    required this.currentFilter,
    this.repository,
  });

  static Future<OpticalCenterFilterModel?> open({
    required BuildContext context,
    required OpticalCenterFilterModel currentFilter,
    BaseOpticalCentersRepository? repository,
  }) {
    return Navigator.of(context).push<OpticalCenterFilterModel>(
      MaterialPageRoute(
        builder: (_) => OpticalCentersFilterScreen(
          currentFilter: currentFilter,
          repository: repository,
        ),
      ),
    );
  }

  @override
  BaseScreenState<OpticalCentersFilterScreen> baseScreenCreateState() =>
      _OpticalCentersFilterScreenState();
}

class _OpticalCentersFilterScreenState
    extends BaseScreenState<OpticalCentersFilterScreen> {
  late BaseOpticalCentersRepository _repository;

  late String _locationMode;
  String? _governorate;
  String? _governorateId;
  String? _area;
  String? _areaId;
  String? _service;
  String? _serviceId;
  String? _insurance;
  String? _insuranceId;

  List<GovernorateModel> _governorates = [];
  List<OpticalCenterServiceModel> _services = [];
  List<InsuranceCompanyModel> _insuranceCompanies = [];

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        OpticalCentersRepository(
          OpticalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    final f = widget.currentFilter;
    _locationMode = f.locationMode;
    _governorate = f.governorate;
    _governorateId = f.governorateId;
    _area = f.area;
    _areaId = f.areaId;
    _service = f.service;
    _serviceId = f.serviceId;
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
          .getServicesApi(null)
          .then<Object?>((v) => v)
          .catchError((_) => null),
    ]);
    if (!mounted) return;

    final gov = results[0] as GovernoratesResponseModel?;
    final ins = results[1] as InsuranceCompaniesResponseModel?;
    final spec = results[2] as OpticalCenterServicesResponseModel?;

    setState(() {
      if (gov != null) _governorates = gov.data;
      if (ins != null) _insuranceCompanies = ins.data;
      if (spec != null) {
        _services = spec.data;
      }
    });
  }

  void _clearAll() {
    setState(() {
      _locationMode = 'area';
      _governorate = _governorateId = _area = _areaId = null;
      _service = _serviceId = null;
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
        service: _service,
        serviceId: _serviceId,
        insuranceCompany: _insurance,
        insuranceCompanyId: _insuranceId,
        clearGovernorate: saved || _governorateId == null,
        clearArea: saved || _areaId == null,
        clearService: _serviceId == null,
        clearInsurance: _insuranceId == null,
      ),
    );
  }

  Widget _buildServiceDropdown() {
    final languageCode = Localizations.localeOf(context).languageCode;
    final allText = context.translate(LocalizationKeys.allServices);
    return AppFilterDropdownWidget<String?>(
      showDividerAbove: true,
      title: context.translate(LocalizationKeys.serviceType),
      value: _services.any((s) => s.id == _serviceId) ? _serviceId : null,
      hintText: allText,
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: Text(
            allText,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: AppColors.textBody,
            ),
          ),
        ),
        ..._services.map(
          (service) => DropdownMenuItem<String?>(
            value: service.id,
            child: Text(
              service.localizedName(languageCode),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: AppColors.buttonBlackTextColor,
              ),
            ),
          ),
        ),
      ],
      onChanged: (id) => setState(() {
        if (id == null || id.isEmpty) {
          _serviceId = _service = null;
        } else {
          _serviceId = id;
          _service = _services
              .firstWhere((s) => s.id == id)
              .localizedName(languageCode);
        }
      }),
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
                    _buildServiceDropdown(),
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
