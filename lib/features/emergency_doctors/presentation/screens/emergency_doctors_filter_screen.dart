import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/usecase.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctor_filter_model.dart';
import 'package:app_health/features/medical_specialties/data/datasources/medical_specialties_api_manager.dart';
import 'package:app_health/features/medical_specialties/data/models/medical_specialties_response_model.dart';
import 'package:app_health/features/medical_specialties/data/repository/medical_specialties_repository.dart';
import 'package:app_health/features/medical_specialties/domain/repositories/base_medical_specialties_repository.dart';
import 'package:app_health/features/medical_specialties/domain/usecases/get_medical_specialties_usecase.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_filter_dropdown_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';

class EmergencyDoctorsFilterScreen extends BaseStatefulScreenWidget {
  final EmergencyDoctorFilterModel currentFilter;
  final ValueChanged<EmergencyDoctorFilterModel> onApply;
  final BaseMedicalSpecialtiesRepository? specialtiesRepository;

  const EmergencyDoctorsFilterScreen({
    super.key,
    required this.currentFilter,
    required this.onApply,
    this.specialtiesRepository,
  });

  static Future<void> open({
    required BuildContext context,
    required EmergencyDoctorFilterModel currentFilter,
    required ValueChanged<EmergencyDoctorFilterModel> onApply,
    BaseMedicalSpecialtiesRepository? specialtiesRepository,
  }) {
    return Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => EmergencyDoctorsFilterScreen(
          currentFilter: currentFilter,
          onApply: onApply,
          specialtiesRepository: specialtiesRepository,
        ),
      ),
    );
  }

  @override
  BaseScreenState<EmergencyDoctorsFilterScreen> baseScreenCreateState() =>
      _EmergencyDoctorsFilterScreenState();
}

class _EmergencyDoctorsFilterScreenState
    extends BaseScreenState<EmergencyDoctorsFilterScreen> {
  late MedicalSpecialtyModel? _specialty = widget.currentFilter.specialty;
  late EmergencyDoctorGender _gender = widget.currentFilter.gender;
  late EmergencyDoctorMinimumRating _rating =
      widget.currentFilter.minimumRating;
  List<MedicalSpecialtyModel> _specialties = [];

  @override
  void initState() {
    super.initState();
    _fetchSpecialties();
  }

  Future<void> _fetchSpecialties() async {
    final useCase = GetMedicalSpecialtiesUseCase(
      widget.specialtiesRepository ??
          MedicalSpecialtiesRepository(
            MedicalSpecialtiesApiManager(GetIt.I<DioApiManager>()),
          ),
      isEmergency: true,
    );
    final result = await useCase(NoParams());
    if (!mounted) return;

    result.fold(
      (error) => showFeedbackMessage(
        error.isMessageLocalizationKey
            ? context.translate(error.message)
            : error.message,
      ),
      (response) => setState(() {
        _specialties = List.of(response.data)
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));
      }),
    );
  }

  void _clearAll() {
    setState(() {
      _specialty = null;
      _gender = EmergencyDoctorGender.all;
      _rating = EmergencyDoctorMinimumRating.all;
    });
  }

  String _genderLabel(EmergencyDoctorGender gender) =>
      context.translate(switch (gender) {
        EmergencyDoctorGender.all => LocalizationKeys.all,
        EmergencyDoctorGender.male => LocalizationKeys.maleDoctor,
        EmergencyDoctorGender.female => LocalizationKeys.femaleDoctor,
      });

  String _ratingLabel(EmergencyDoctorMinimumRating rating) =>
      context.translate(switch (rating) {
        EmergencyDoctorMinimumRating.all => LocalizationKeys.all,
        EmergencyDoctorMinimumRating.fourAndAbove =>
          LocalizationKeys.ratingFourAndAbove,
        EmergencyDoctorMinimumRating.fourAndHalfAndAbove =>
          LocalizationKeys.ratingFourAndHalfAndAbove,
      });

  Widget _buildSectionTitle(String key) {
    return Padding(
      padding: EdgeInsets.only(top: 20.h, bottom: 12.h),
      child: Text(
        context.translate(key),
        style: TextStyle(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildChips<T>({
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required ValueChanged<T> onSelected,
  }) {
    return Row(
      spacing: 10.w,
      children: [
        for (final value in values)
          Expanded(
            child: InkWell(
              onTap: () => setState(() => onSelected(value)),
              borderRadius: BorderRadius.circular(24.r),
              child: Container(
                height: 46.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value == selected
                      ? AppColors.chipSelectedBg
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: value == selected
                        ? AppColors.colorPrimary
                        : AppColors.borderSubtle,
                  ),
                ),
                child: Text(
                  label(value),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: value == selected
                        ? FontWeight.bold
                        : FontWeight.w500,
                    color: value == selected
                        ? AppColors.textSecondaryColor
                        : AppColors.textBody,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        screenTitle: context.translate(LocalizationKeys.emergencyFilterTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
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
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: _clearAll,
                          child: Text(
                            context.translate(LocalizationKeys.clearAll),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.colorPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    _buildSectionTitle(LocalizationKeys.specialty),
                    AppFilterDropdownWidget<String>(
                      value: _specialty?.id,
                      hintText: context.translate(
                        LocalizationKeys.chooseSpecialtyHint,
                      ),
                      items: [
                        for (final specialty in _specialties)
                          DropdownMenuItem(
                            value: specialty.id,
                            child: Text(
                              specialty.getName(context),
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                      ],
                      onChanged: (id) => setState(() {
                        _specialty = _specialties.firstWhere((s) => s.id == id);
                      }),
                    ),
                    _buildSectionTitle(LocalizationKeys.doctorGender),
                    _buildChips<EmergencyDoctorGender>(
                      values: EmergencyDoctorGender.values,
                      selected: _gender,
                      label: _genderLabel,
                      onSelected: (value) => _gender = value,
                    ),
                    _buildSectionTitle(LocalizationKeys.rating),
                    _buildChips<EmergencyDoctorMinimumRating>(
                      values: EmergencyDoctorMinimumRating.values,
                      selected: _rating,
                      label: _ratingLabel,
                      onSelected: (value) => _rating = value,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: AppColors.borderSubtle),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              child: SizedBox(
                width: double.infinity,
                child: AppElevatedButton.withTitle(
                  title: context.translate(LocalizationKeys.showDoctors),
                  color: AppColors.colorPrimary,
                  onPressed: () {
                    widget.onApply(
                      EmergencyDoctorFilterModel(
                        specialty: _specialty,
                        gender: _gender,
                        minimumRating: _rating,
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
