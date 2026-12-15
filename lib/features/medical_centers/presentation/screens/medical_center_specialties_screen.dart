import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:app_health/features/hospital_list/presentation/widgets/hospital_search_bar_widget.dart';
import 'package:app_health/features/medical_centers/data/datasources/medical_centers_api_manager.dart';
import 'package:app_health/features/medical_centers/data/repository/medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_specialties_use_case.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_center_specialties_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/screens/medical_centers_list_screen.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_specialty_row_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

/// Step 1 of the medical centers flow: choose a specialty ("الكل" first).
class MedicalCenterSpecialtiesScreen extends StatefulWidget {
  final BaseMedicalCentersRepository? repository;

  const MedicalCenterSpecialtiesScreen({super.key, this.repository});

  static const String routeName = '/medical-centers';

  static void open({required BuildContext context}) {
    context.push(routeName);
  }

  @override
  State<MedicalCenterSpecialtiesScreen> createState() =>
      _MedicalCenterSpecialtiesScreenState();
}

class _MedicalCenterSpecialtiesScreenState
    extends State<MedicalCenterSpecialtiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final MedicalCenterSpecialtiesBloc _bloc;

  @override
  void initState() {
    super.initState();
    final repository =
        widget.repository ??
        MedicalCentersRepository(
          MedicalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    _bloc = MedicalCenterSpecialtiesBloc(
      getSpecialtiesUseCase: GetMedicalCenterSpecialtiesUseCase(repository),
    )..add(GetMedicalCenterSpecialtiesEvent());
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Scaffold(
        backgroundColor: AppColors.white,
        appBar: CustomAppBar(
          showLocation: false,
          screenTitle: context.translate(LocalizationKeys.medicalCenters),
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                Text(
                  context.translate(LocalizationKeys.chooseCenterSpecialty),
                  style: TextStyle(
                    fontSize: 24.sp,
                    height: 38 / 24,
                    fontWeight: FontWeight.w600,
                    color: AppColors.hospitalTextPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  context.translate(LocalizationKeys.chooseCenterSpecialtyDesc),
                  style: TextStyle(
                    fontSize: 14.sp,
                    height: 24 / 14,
                    color: AppColors.labelSubtitle,
                  ),
                ),
                SizedBox(height: 16.h),
                HospitalSearchBarWidget(
                  controller: _searchController,
                  hintText: context.translate(
                    LocalizationKeys.searchSpecialtyHint,
                  ),
                  hintColor: AppColors.labelSubtitle,
                  onChanged: (value) => _bloc.add(
                    GetMedicalCenterSpecialtiesEvent(search: value),
                  ),
                ),
                SizedBox(height: 16.h),
                Expanded(
                  child:
                      BlocBuilder<
                        MedicalCenterSpecialtiesBloc,
                        MedicalCenterSpecialtiesState
                      >(builder: _buildContent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    MedicalCenterSpecialtiesState state,
  ) {
    if (state is MedicalCenterSpecialtiesLoadingState) {
      return const Center(child: LoaderWidget());
    }
    if (state is MedicalCenterSpecialtiesErrorState) {
      return AppErrorWidget(
        errorMessage: state.message,
        isLocalizationKey: state.isLocalizationKey,
        onRetry: () => _bloc.add(
          GetMedicalCenterSpecialtiesEvent(search: _searchController.text),
        ),
      );
    }
    if (state is MedicalCenterSpecialtiesLoadedState) {
      if (state.specialties.isEmpty) {
        return Center(
          child: Text(
            context.translate(LocalizationKeys.noSpecialtiesFound),
            style: TextStyle(fontSize: 14.sp, color: AppColors.textSecondary),
          ),
        );
      }
      return ListView.separated(
        padding: EdgeInsets.only(bottom: 24.h),
        itemCount: state.specialties.length,
        separatorBuilder: (_, _) => SizedBox(height: 8.h),
        itemBuilder: (context, index) {
          final specialty = state.specialties[index];
          final name = specialty.localizedName(
            Localizations.localeOf(context).languageCode,
          );
          return MedicalCenterSpecialtyRowWidget(
            name: name,
            iconUrl: specialty.iconUrl,
            onTap: () => MedicalCentersListScreen.open(
              context: context,
              specialtyId: specialty.isAll ? null : specialty.id,
              specialtyName: specialty.isAll ? null : name,
            ),
          );
        },
      );
    }
    return const SizedBox.shrink();
  }
}
