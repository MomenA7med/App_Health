import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:app_health/features/core/presentation/widgets/custom_app_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/send_prescription/data/datasources/send_prescription_api_manager.dart';
import 'package:app_health/features/send_prescription/data/repositories/send_prescription_repository.dart';
import 'package:app_health/features/send_prescription/domain/repositories/base_send_prescription_repository.dart';
import 'package:app_health/features/send_prescription/domain/usecases/get_prescription_governorates_use_case.dart';
import 'package:app_health/features/send_prescription/domain/usecases/get_prescription_pharmacies_use_case.dart';
import 'package:app_health/features/send_prescription/domain/usecases/get_prescription_saved_addresses_use_case.dart';
import 'package:app_health/features/send_prescription/domain/usecases/send_prescription_use_case.dart';
import 'package:app_health/features/send_prescription/presentation/bloc/send_prescription_bloc.dart';
import 'package:app_health/features/send_prescription/presentation/bloc/send_prescription_event.dart';
import 'package:app_health/features/send_prescription/presentation/bloc/send_prescription_state.dart';
import 'package:app_health/features/send_prescription/presentation/screens/prescription_sent_screen.dart';
import 'package:app_health/features/send_prescription/presentation/widgets/prescription_attachment_card_widget.dart';
import 'package:app_health/features/send_prescription/presentation/widgets/select_pharmacies_bottom_sheet.dart';
import 'package:app_health/features/pharmacies_list/data/models/pharmacy_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_rating_widget.dart';
import 'package:app_health/features/widgets/location_filter_selector_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/feedback/feedback_message.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';

class SendPrescriptionScreen extends StatelessWidget {
  final String? imagePath;
  final List<String>? imagePaths;
  final bool isWithoutPrescription;
  final String? preselectedPharmacyId;
  final BaseSendPrescriptionRepository? repository;

  const SendPrescriptionScreen({
    super.key,
    this.imagePath,
    this.imagePaths,
    this.isWithoutPrescription = false,
    this.preselectedPharmacyId,
    this.repository,
  });

  static const String routeName = '/send-prescription';

  static Future<T?> open<T>(
    BuildContext context, {
    String? imagePath,
    List<String>? imagePaths,
    bool isWithoutPrescription = false,
    String? preselectedPharmacyId,
  }) {
    return context.push<T>(
      routeName,
      extra: {
        'imagePath': imagePath,
        'imagePaths': imagePaths,
        'isWithoutPrescription': isWithoutPrescription,
        'preselectedPharmacyId': preselectedPharmacyId,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveRepo =
        repository ??
        SendPrescriptionRepository(
          SendPrescriptionApiManager(GetIt.I<DioApiManager>()),
        );

    final sendUseCase = SendPrescriptionUseCase(effectiveRepo);
    final govUseCase = GetPrescriptionGovernoratesUseCase(effectiveRepo);
    final pharmUseCase = GetPrescriptionPharmaciesUseCase(effectiveRepo);
    final addressUseCase = GetPrescriptionSavedAddressesUseCase(effectiveRepo);

    final effectiveImagePath =
        imagePath ??
        (imagePaths != null && imagePaths!.isNotEmpty
            ? imagePaths!.first
            : null);

    return BlocProvider<SendPrescriptionBloc>(
      create: (context) =>
          SendPrescriptionBloc(
            sendPrescriptionUseCase: sendUseCase,
            getGovernoratesUseCase: govUseCase,
            getPharmaciesUseCase: pharmUseCase,
            getSavedAddressesUseCase: addressUseCase,
          )..add(
            InitSendPrescriptionEvent(
              imagePath: effectiveImagePath,
              imagePaths: imagePaths,
              isWithoutPrescription: isWithoutPrescription,
              preselectedPharmacyId: preselectedPharmacyId,
            ),
          ),
      child: SendPrescriptionScreenContent(imagePaths: imagePaths),
    );
  }
}

class SendPrescriptionScreenContent extends StatefulWidget {
  final List<String>? imagePaths;

  const SendPrescriptionScreenContent({super.key, this.imagePaths});

  @override
  State<SendPrescriptionScreenContent> createState() =>
      _SendPrescriptionScreenContentState();
}

class _SendPrescriptionScreenContentState
    extends State<SendPrescriptionScreenContent> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String _getSubmitButtonTitle(BuildContext context, int count) {
    if (count == 2) {
      return context.translate(LocalizationKeys.sendToTwoPharmacies);
    } else if (count > 2) {
      return context
          .translate(LocalizationKeys.sendToPharmacies)
          .replaceAll('{count}', count.toString());
    }
    return context.translate(LocalizationKeys.sendPrescription);
  }

  String _getRecipientSummaryText(BuildContext context, int count) {
    if (count == 1) {
      return context.translate(LocalizationKeys.onePharmacySelected);
    } else if (count == 2) {
      return context.translate(LocalizationKeys.twoPharmaciesSelected);
    } else if (count > 2) {
      return context
          .translate(LocalizationKeys.selectedPharmaciesCount)
          .replaceAll('{count}', count.toString());
    }
    return context.translate(LocalizationKeys.selectPharmacies);
  }

  Widget _buildDirectPharmacyCard(PharmacyModel pharmacy) {
    final logo = pharmacy.logoUrl?.trim();
    final subtitle = [
      if (pharmacy.branchName?.trim().isNotEmpty == true) pharmacy.branchName!,
      if (pharmacy.address.isNotEmpty) pharmacy.address,
    ].join(' · ');
    final ratingStyle = TextStyle(
      fontSize: 12.sp,
      height: 20 / 12,
      fontWeight: FontWeight.w500,
      color: AppColors.hospitalTextPrimary,
    );

    return Container(
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11.r),
              child: logo != null && logo.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: logo,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _pharmacyLogoFallback(),
                      placeholder: (_, __) => _pharmacyLogoFallback(),
                    )
                  : _pharmacyLogoFallback(),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacy.name,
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
                SizedBox(height: 4.h),
                AppRatingWidget(
                  ratingAverage: pharmacy.ratingAverage,
                  totalReviews: pharmacy.totalReviews,
                  starSize: 14,
                  ratingStyle: ratingStyle,
                  reviewsStyle: ratingStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pharmacyLogoFallback() {
    return Container(
      color: AppColors.hospitalBrandTint,
      alignment: Alignment.center,
      child: Icon(
        Icons.local_pharmacy_outlined,
        size: 28.r,
        color: AppColors.colorPrimary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: CustomAppBar(
        showLocation: false,
        screenTitle: context.translate(LocalizationKeys.orderDetailsTitle),
      ),
      body: BlocConsumer<SendPrescriptionBloc, SendPrescriptionState>(
        listener: (context, state) {
          if (state.status == SendPrescriptionStatus.success &&
              state.submittedOrder != null) {
            PrescriptionSentScreen.open(context, order: state.submittedOrder!);
          } else if (state.status == SendPrescriptionStatus.error &&
              state.errorMessage != null) {
            showFeedbackMessage(
              state.isErrorLocalizationKey
                  ? context.translate(state.errorMessage!)
                  : state.errorMessage!,
              context: context,
              feedbackStyle: FeedbackStyle.snackBar,
            );
          }
        },
        builder: (context, state) {
          if (state.status == SendPrescriptionStatus.loading) {
            return const Center(child: LoaderWidget());
          }

          final selectedPharmacies = state.selectedPharmacies;
          final isLocationModeArea = state.locationStrategy == 0;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 12.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Attached Prescription or Without Prescription Indicator
                      if (!state.isWithoutPrescription &&
                          state.imagePath != null) ...[
                        PrescriptionAttachmentCardWidget(
                          imagePath: state.imagePath,
                          imagePaths: state.imagePaths,
                          onRemove: () {
                            context.read<SendPrescriptionBloc>().add(
                              const SetPrescriptionImageEvent(null),
                            );
                          },
                          onRemoveAt: (index) {
                            final remaining = [...state.imagePaths]
                              ..removeAt(index);
                            context.read<SendPrescriptionBloc>().add(
                              SetPrescriptionImageEvent(
                                remaining.isNotEmpty ? remaining.first : null,
                                imagePaths: remaining.isNotEmpty
                                    ? remaining
                                    : null,
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                      ],

                      if (!state.isDirectPharmacy) ...[
                        // 2. Location Strategy Selector
                        LocationFilterSelectorWidget(
                          locationMode: isLocationModeArea ? 'area' : 'saved',
                          onLocationModeChanged: (mode) {
                            context.read<SendPrescriptionBloc>().add(
                              ChangeLocationStrategyEvent(
                                mode == 'saved' ? 1 : 0,
                              ),
                            );
                          },
                          governorates: state.governorates,
                          selectedGovernorateId: state.selectedGovernorate?.id,
                          selectedGovernorateName:
                              state.selectedGovernorate?.name,
                          selectedAreaId: state.selectedArea?.id,
                          selectedAreaName: state.selectedArea?.name,
                          onGovernorateChanged: (id, name) {
                            final matches = state.governorates.where(
                              (g) => g.id == id,
                            );
                            if (matches.isNotEmpty) {
                              context.read<SendPrescriptionBloc>().add(
                                SelectGovernorateEvent(matches.first),
                              );
                            }
                          },
                          onAreaChanged: (id, name) {
                            final areas =
                                state.selectedGovernorate?.areas ?? [];
                            final matches = areas.where((a) => a.id == id);
                            if (matches.isNotEmpty) {
                              context.read<SendPrescriptionBloc>().add(
                                SelectAreaEvent(matches.first),
                              );
                            }
                          },
                          selectedSavedAddress: state.selectedSavedAddress,
                          onSavedAddressChanged: (address) {
                            context.read<SendPrescriptionBloc>().add(
                              SelectSavedAddressEvent(address),
                            );
                          },
                        ),
                        SizedBox(height: 20.h),
                      ],

                      // 3. Recipient Pharmacies Section ("إرسال إلى")
                      Text(
                        context.translate(LocalizationKeys.sendTo),
                        style: TextStyle(
                          fontSize: 16.sp,
                          height: 26 / 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.hospitalTextPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      if (state.isDirectPharmacy)
                        _buildDirectPharmacyCard(selectedPharmacies.first)
                      else ...[
                        // Trigger dropdown container
                        InkWell(
                          onTap: () {
                            if (state.isLoadingPharmacies) return;
                            SelectPharmaciesBottomSheet.show(
                              context: context,
                              availablePharmacies: state.availablePharmacies,
                              initialSelectedPharmacies:
                                  state.selectedPharmacies,
                              onConfirm: (selectedList) {
                                // Reset and replace
                                for (final p in state.selectedPharmacies) {
                                  if (!selectedList.any((s) => s.id == p.id)) {
                                    context.read<SendPrescriptionBloc>().add(
                                      RemovePharmacyEvent(p.id),
                                    );
                                  }
                                }
                                for (final p in selectedList) {
                                  if (!state.selectedPharmacies.any(
                                    (s) => s.id == p.id,
                                  )) {
                                    context.read<SendPrescriptionBloc>().add(
                                      ToggleSelectPharmacyEvent(p),
                                    );
                                  }
                                }
                              },
                            );
                          },
                          borderRadius: BorderRadius.circular(999),
                          splashFactory: NoSplash.splashFactory,
                          highlightColor: Colors.transparent,
                          child: Container(
                            height: 52.h,
                            padding: EdgeInsets.symmetric(horizontal: 16.w),
                            decoration: BoxDecoration(
                              color: selectedPharmacies.isNotEmpty
                                  ? AppColors.white
                                  : AppColors.hospitalSurfaceMuted,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  selectedPharmacies.isNotEmpty
                                      ? _getRecipientSummaryText(
                                          context,
                                          selectedPharmacies.length,
                                        )
                                      : (isLocationModeArea &&
                                                state.selectedGovernorate ==
                                                    null
                                            ? context.translate(
                                                LocalizationKeys
                                                    .chooseGovAndAreaFirst,
                                              )
                                            : context.translate(
                                                LocalizationKeys
                                                    .selectPharmacies,
                                              )),
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    height: 24 / 14,
                                    fontWeight: selectedPharmacies.isNotEmpty
                                        ? FontWeight.w500
                                        : FontWeight.w400,
                                    color: selectedPharmacies.isNotEmpty
                                        ? AppColors.hospitalTextPrimary
                                        : AppColors.chatMutedText,
                                  ),
                                ),
                                if (state.isLoadingPharmacies)
                                  SizedBox(
                                    width: 20.r,
                                    height: 20.r,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.colorPrimary,
                                    ),
                                  )
                                else
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 24.r,
                                    color: AppColors.hospitalTextPrimary,
                                  ),
                              ],
                            ),
                          ),
                        ),

                        // Selected Pharmacies Chips
                        if (selectedPharmacies.isNotEmpty) ...[
                          SizedBox(height: 10.h),
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 8.h,
                            children: selectedPharmacies.map((pharmacy) {
                              return Container(
                                height: 40.h,
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                decoration: BoxDecoration(
                                  color: AppColors.lightBlue,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      pharmacy.displayName,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        height: 24 / 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.emergencyBadgeText,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        context
                                            .read<SendPrescriptionBloc>()
                                            .add(
                                              RemovePharmacyEvent(pharmacy.id),
                                            );
                                      },
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 16.r,
                                        color: AppColors.emergencyBadgeText,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                      SizedBox(height: 20.h),

                      // 4. Notes Section ("ملاحظات (اختياري)")
                      Text(
                        context.translate(
                          state.isWithoutPrescription
                              ? LocalizationKeys.orderDetailsRequired
                              : LocalizationKeys.orderNotesOptional,
                        ),
                        style: TextStyle(
                          fontSize: 16.sp,
                          height: 26 / 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.hospitalTextPrimary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        height: 96.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(24.r),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: TextField(
                          controller: _notesController,
                          maxLines: null,
                          onChanged: (val) {
                            context.read<SendPrescriptionBloc>().add(
                              UpdateOrderDetailsEvent(val),
                            );
                          },
                          decoration: InputDecoration(
                            hintText: context.translate(
                              state.isWithoutPrescription
                                  ? LocalizationKeys.orderDetailsRequiredHint
                                  : LocalizationKeys.orderNotesHint,
                            ),
                            hintStyle: TextStyle(
                              fontSize: 14.sp,
                              height: 24 / 14,
                              color: AppColors.chatMutedText,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),

              // Sticky Bottom Action CTA
              Container(
                padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 12.h),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.cardBorder)),
                ),
                child: SafeArea(
                  top: false,
                  child: state.status == SendPrescriptionStatus.submitting
                      ? const Center(child: LoaderWidget())
                      : SizedBox(
                          width: double.infinity,
                          height: 48.h,
                          child: AppElevatedButton.withTitle(
                            title: _getSubmitButtonTitle(
                              context,
                              selectedPharmacies.length,
                            ),
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                            shape: const StadiumBorder(),
                            color: state.canSubmit
                                ? AppColors.colorPrimary
                                : AppColors.cardBorder,
                            textColor: state.canSubmit
                                ? AppColors.buttonWhiteTextColor
                                : AppColors.textMuted,
                            onPressed: state.canSubmit
                                ? () {
                                    context.read<SendPrescriptionBloc>().add(
                                      const SubmitPrescriptionOrderEvent(),
                                    );
                                  }
                                : null,
                          ),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
