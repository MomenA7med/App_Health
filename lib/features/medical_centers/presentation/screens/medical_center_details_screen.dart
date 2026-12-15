import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/medical_centers/data/datasources/medical_centers_api_manager.dart';
import 'package:app_health/features/medical_centers/data/repository/medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/repositories/base_medical_centers_repository.dart';
import 'package:app_health/features/medical_centers/domain/usecases/get_medical_center_profile_use_case.dart';
import 'package:app_health/features/medical_centers/domain/usecases/toggle_medical_center_favorite_use_case.dart';
import 'package:app_health/features/medical_centers/presentation/bloc/medical_center_details_bloc.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_about_tab_widget.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_details_header_widget.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_insurance_tab_widget.dart';
import 'package:app_health/features/medical_centers/presentation/widgets/medical_center_specialties_tab_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';

class MedicalCenterDetailsScreen extends StatelessWidget {
  final String id;
  final BaseMedicalCentersRepository? repository;

  const MedicalCenterDetailsScreen({
    super.key,
    required this.id,
    this.repository,
  });

  static const String routeName = '/medical-center-details';

  static void open(BuildContext context, {required String id}) {
    context.push(routeName, extra: {'id': id});
  }

  @override
  Widget build(BuildContext context) {
    final repo =
        repository ??
        MedicalCentersRepository(
          MedicalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    return BlocProvider<MedicalCenterDetailsBloc>(
      create: (_) => MedicalCenterDetailsBloc(
        getProfileUseCase: GetMedicalCenterProfileUseCase(repo),
        toggleFavoriteUseCase: ToggleMedicalCenterFavoriteUseCase(repo),
      )..add(FetchMedicalCenterDetailsEvent(id)),
      child: _MedicalCenterDetailsBody(id: id),
    );
  }
}

class _MedicalCenterDetailsBody extends BaseStatefulScreenWidget {
  final String id;

  const _MedicalCenterDetailsBody({required this.id});

  @override
  BaseScreenState<_MedicalCenterDetailsBody> baseScreenCreateState() =>
      _MedicalCenterDetailsBodyState();
}

class _MedicalCenterDetailsBodyState
    extends BaseScreenState<_MedicalCenterDetailsBody> {
  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: BlocConsumer<MedicalCenterDetailsBloc, MedicalCenterDetailsState>(
        listenWhen: (previous, current) =>
            current is MedicalCenterDetailsLoadedState &&
            current.favoriteError != null,
        listener: (context, state) {
          if (state is MedicalCenterDetailsLoadedState &&
              state.favoriteError != null) {
            showFeedbackMessage(
              state.favoriteErrorIsKey
                  ? context.translate(state.favoriteError!)
                  : state.favoriteError!,
            );
          }
        },
        builder: (context, state) {
          if (state is MedicalCenterDetailsErrorState) {
            return AppErrorWidget(
              errorMessage: state.message,
              isLocalizationKey: state.isLocalizationKey,
              onRetry: () => context.read<MedicalCenterDetailsBloc>().add(
                FetchMedicalCenterDetailsEvent(widget.id),
              ),
            );
          }
          if (state is! MedicalCenterDetailsLoadedState) {
            return const Center(child: LoaderWidget());
          }

          final profile = state.profile;
          return SingleChildScrollView(
            child: Column(
              children: [
                MedicalCenterDetailsHeaderWidget(
                  center: profile.header,
                  isFavorite: state.isFavorite,
                  activeTab: state.activeTab,
                  onBackTap: () => Navigator.of(context).maybePop(),
                  onFavoriteTap: () => context
                      .read<MedicalCenterDetailsBloc>()
                      .add(const ToggleMedicalCenterDetailsFavoriteEvent()),
                  onTabSelected: (tab) => context
                      .read<MedicalCenterDetailsBloc>()
                      .add(ChangeMedicalCenterTabEvent(tab)),
                ),
                if (state.activeTab == 0)
                  MedicalCenterSpecialtiesTabWidget(
                    specialties: profile.specialties,
                  )
                else if (state.activeTab == 1)
                  MedicalCenterInsuranceTabWidget(
                    companies: profile.insuranceCompanies,
                  )
                else
                  MedicalCenterAboutTabWidget(profile: profile),
              ],
            ),
          );
        },
      ),
    );
  }
}
