import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/optical_centers/data/datasources/optical_centers_api_manager.dart';
import 'package:app_health/features/optical_centers/data/repository/optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/repositories/base_optical_centers_repository.dart';
import 'package:app_health/features/optical_centers/domain/usecases/get_optical_center_profile_use_case.dart';
import 'package:app_health/features/optical_centers/domain/usecases/toggle_optical_center_favorite_use_case.dart';
import 'package:app_health/features/optical_centers/presentation/bloc/optical_center_details_bloc.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_about_tab_widget.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_details_header_widget.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_insurance_tab_widget.dart';
import 'package:app_health/features/optical_centers/presentation/widgets/optical_center_services_tab_widget.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';

class OpticalCenterDetailsScreen extends StatelessWidget {
  final String id;
  final BaseOpticalCentersRepository? repository;

  const OpticalCenterDetailsScreen({
    super.key,
    required this.id,
    this.repository,
  });

  static const String routeName = '/optical-center-details';

  static void open(BuildContext context, {required String id}) {
    context.push(routeName, extra: {'id': id});
  }

  @override
  Widget build(BuildContext context) {
    final repo =
        repository ??
        OpticalCentersRepository(
          OpticalCentersApiManager(GetIt.I<DioApiManager>()),
        );
    return BlocProvider<OpticalCenterDetailsBloc>(
      create: (_) => OpticalCenterDetailsBloc(
        getProfileUseCase: GetOpticalCenterProfileUseCase(repo),
        toggleFavoriteUseCase: ToggleOpticalCenterFavoriteUseCase(repo),
      )..add(FetchOpticalCenterDetailsEvent(id)),
      child: _OpticalCenterDetailsBody(id: id),
    );
  }
}

class _OpticalCenterDetailsBody extends BaseStatefulScreenWidget {
  final String id;

  const _OpticalCenterDetailsBody({required this.id});

  @override
  BaseScreenState<_OpticalCenterDetailsBody> baseScreenCreateState() =>
      _OpticalCenterDetailsBodyState();
}

class _OpticalCenterDetailsBodyState
    extends BaseScreenState<_OpticalCenterDetailsBody> {
  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: BlocConsumer<OpticalCenterDetailsBloc, OpticalCenterDetailsState>(
        listenWhen: (previous, current) =>
            current is OpticalCenterDetailsLoadedState &&
            current.favoriteError != null,
        listener: (context, state) {
          if (state is OpticalCenterDetailsLoadedState &&
              state.favoriteError != null) {
            showFeedbackMessage(
              state.favoriteErrorIsKey
                  ? context.translate(state.favoriteError!)
                  : state.favoriteError!,
            );
          }
        },
        builder: (context, state) {
          if (state is OpticalCenterDetailsErrorState) {
            return AppErrorWidget(
              errorMessage: state.message,
              isLocalizationKey: state.isLocalizationKey,
              onRetry: () => context.read<OpticalCenterDetailsBloc>().add(
                FetchOpticalCenterDetailsEvent(widget.id),
              ),
            );
          }
          if (state is! OpticalCenterDetailsLoadedState) {
            return const Center(child: LoaderWidget());
          }

          final profile = state.profile;
          return SingleChildScrollView(
            child: Column(
              children: [
                OpticalCenterDetailsHeaderWidget(
                  center: profile.header,
                  isFavorite: state.isFavorite,
                  activeTab: state.activeTab,
                  onBackTap: () => Navigator.of(context).maybePop(),
                  onFavoriteTap: () => context
                      .read<OpticalCenterDetailsBloc>()
                      .add(const ToggleOpticalCenterDetailsFavoriteEvent()),
                  onTabSelected: (tab) => context
                      .read<OpticalCenterDetailsBloc>()
                      .add(ChangeOpticalCenterTabEvent(tab)),
                ),
                if (state.activeTab == 0)
                  OpticalCenterServicesTabWidget(services: profile.services)
                else if (state.activeTab == 1)
                  OpticalCenterInsuranceTabWidget(
                    companies: profile.insuranceCompanies,
                  )
                else
                  OpticalCenterAboutTabWidget(profile: profile),
              ],
            ),
          );
        },
      ),
    );
  }
}
