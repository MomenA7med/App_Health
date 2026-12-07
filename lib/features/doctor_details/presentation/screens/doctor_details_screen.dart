import 'package:app_health/features/chat/data/models/chat_enums.dart';
import 'package:app_health/features/chat/presentation/start_chat.dart';
import 'package:app_health/features/widgets/app_error_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/widgets/base_stateful_screen_widget.dart';
import 'package:app_health/features/doctor_details/data/datasources/doctor_details_api_manager.dart';
import 'package:app_health/features/doctor_details/data/repository/doctor_details_repository.dart';
import 'package:app_health/features/doctor_details/domain/usecases/get_doctor_profile_use_case.dart';
import 'package:app_health/features/doctor_details/domain/usecases/get_doctor_reviews_use_case.dart';
import 'package:app_health/features/doctor_details/presentation/bloc/doctor_details_bloc.dart';
import 'package:app_health/features/doctor_details/presentation/bloc/doctor_details_event.dart';
import 'package:app_health/features/doctor_details/presentation/bloc/doctor_details_state.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_about_tab_widget.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_booking_bottom_bar_widget.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_details_clinic_card_widget.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_details_header_widget.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_details_tabs_widget.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/doctor_reviews_tab_widget.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/features/doctor_details/presentation/widgets/emergency_doctor_profile_view.dart';
import 'package:app_health/features/emergency_call/presentation/screens/emergency_call_screen.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';

class DoctorDetailsScreen extends StatelessWidget {
  final String doctorId;
  final double? consultationFee;

  /// Set when opened from the emergency list; switches to the emergency design.
  final EmergencyDoctorModel? emergencyDoctor;

  const DoctorDetailsScreen({
    super.key,
    required this.doctorId,
    this.consultationFee,
    this.emergencyDoctor,
  });

  static const String routeName = '/doctor-details';

  static void open(
    BuildContext context, {
    required String doctorId,
    double? consultationFee,
    EmergencyDoctorModel? emergencyDoctor,
  }) {
    context.push(
      routeName,
      extra: {
        'doctorId': doctorId,
        'consultationFee': consultationFee,
        'emergencyDoctor': emergencyDoctor,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final DioApiManager dioApiManager = GetIt.I<DioApiManager>();
    final DoctorDetailsRepository repository = DoctorDetailsRepository(
      DoctorDetailsApiManager(dioApiManager),
    );
    final GetDoctorProfileUseCase profileUseCase = GetDoctorProfileUseCase(
      repository,
    );
    final GetDoctorReviewsUseCase reviewsUseCase = GetDoctorReviewsUseCase(
      repository,
    );

    return BlocProvider<DoctorDetailsBloc>(
      create: (BuildContext context) => DoctorDetailsBloc(
        getDoctorProfileUseCase: profileUseCase,
        getDoctorReviewsUseCase: reviewsUseCase,
      )..add(FetchDoctorDetailsEvent(doctorId: doctorId)),
      child: DoctorDetailsScreenContent(
        doctorId: doctorId,
        consultationFee: consultationFee,
        emergencyDoctor: emergencyDoctor,
      ),
    );
  }
}

class DoctorDetailsScreenContent extends BaseStatefulScreenWidget {
  final String doctorId;
  final double? consultationFee;
  final EmergencyDoctorModel? emergencyDoctor;

  const DoctorDetailsScreenContent({
    super.key,
    required this.doctorId,
    this.consultationFee,
    this.emergencyDoctor,
  });

  @override
  BaseScreenState<DoctorDetailsScreenContent> baseScreenCreateState() =>
      _DoctorDetailsScreenContentState();
}

class _DoctorDetailsScreenContentState
    extends BaseScreenState<DoctorDetailsScreenContent> {
  @override
  Widget baseScreenBuild(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocConsumer<DoctorDetailsBloc, DoctorDetailsState>(
        listener: (context, state) {
          if (state is DoctorDetailsLoadingState) {
            showLoading();
          } else {
            hideLoading();
          }
          if (state is DoctorDetailsErrorState) {
            showFeedbackMessage(
              state.isLocalizationKey
                  ? context.translate(state.errorMessage)
                  : state.errorMessage,
            );
          }
        },
        builder: (context, state) {
          if (state is DoctorDetailsErrorState) {
            return AppErrorWidget(
              errorMessage: state.errorMessage,
              onRetry: () {
                context.read<DoctorDetailsBloc>().add(
                  FetchDoctorDetailsEvent(doctorId: widget.doctorId),
                );
              },
            );
          }

          final emergencyDoctor = widget.emergencyDoctor;
          if (state is DoctorDetailsLoadedState && emergencyDoctor != null) {
            final bloc = context.read<DoctorDetailsBloc>();
            return EmergencyDoctorProfileView(
              state: state,
              emergencyDoctor: emergencyDoctor,
              onBackTap: () => context.pop(),
              onFavoriteTap: () => bloc.add(const ToggleDoctorFavoriteEvent()),
              onTabChanged: (tabIndex) =>
                  bloc.add(ChangeDoctorDetailsTabEvent(tabIndex: tabIndex)),
              onStartCall: () => EmergencyCallScreen.open(
                context: context,
                doctor: emergencyDoctor,
              ),
            );
          }

          if (state is DoctorDetailsLoadedState) {
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Doctor Header Photo + Overlay
                        DoctorDetailsHeaderWidget(
                          doctor: state.doctor,
                          isFavorite: state.isFavorite,
                          onFavoriteTap: () {
                            context.read<DoctorDetailsBloc>().add(
                              const ToggleDoctorFavoriteEvent(),
                            );
                          },
                          onBackTap: () {
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            } else {
                              context.pop();
                            }
                          },
                        ),

                        // Overlapping White Content Card
                        Transform.translate(
                          offset: Offset(0, -20.h),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24.r),
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20.w,
                              vertical: 20.h,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Clinic info & action buttons
                                DoctorDetailsClinicCardWidget(
                                  doctor: state.doctor,
                                  onMessageTap: () => startChat(
                                    context,
                                    targetType: ChatTargetType.doctor,
                                    targetId: widget.doctorId,
                                  ),
                                ),
                                SizedBox(height: 20.h),

                                // Tabs: 2 tabs (About & Reviews)
                                DoctorDetailsTabsWidget(
                                  activeTab: state.activeTab,
                                  onTabChanged: (tabIndex) {
                                    context.read<DoctorDetailsBloc>().add(
                                      ChangeDoctorDetailsTabEvent(
                                        tabIndex: tabIndex,
                                      ),
                                    );
                                  },
                                ),
                                SizedBox(height: 20.h),

                                // Tab Content
                                if (state.activeTab == 0)
                                  DoctorAboutTabWidget(doctor: state.doctor)
                                else
                                  DoctorReviewsTabWidget(
                                    reviews: state.reviews,
                                    isLoading: state.reviewsLoading,
                                    error: state.reviewsError,
                                  ),
                                SizedBox(height: 20.h),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Persistent Bottom Consultation Fee Bar
                DoctorBookingBottomBarWidget(
                  consultationFee: widget.consultationFee,
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
