import 'package:app_health/core/extensions/extension_localization.dart';
import 'package:app_health/features/emergency_call/data/models/submit_review_send_model.dart';
import 'package:app_health/features/emergency_call/presentation/bloc/emergency_call_bloc.dart';
import 'package:app_health/features/emergency_doctors/data/models/emergency_doctors_response_model.dart';
import 'package:app_health/features/widgets/app_buttons/app_elevated_button.dart';
import 'package:app_health/features/widgets/app_buttons/app_outlined_button.dart';
import 'package:app_health/features/widgets/text_field/app_text_form_filed_widget.dart';
import 'package:app_health/res/app_colors.dart';
import 'package:app_health/utils/loaders/loader_widget.dart';
import 'package:app_health/utils/locale/app_localization_keys.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Formats seconds as `m:ss`, or `h:mm:ss` from one hour.
String formatCallDuration(int totalSeconds) {
  final int safe = totalSeconds < 0 ? 0 : totalSeconds;
  final int hours = safe ~/ 3600;
  final int minutes = (safe % 3600) ~/ 60;
  final String seconds = (safe % 60).toString().padLeft(2, '0');
  return hours > 0
      ? '$hours:${minutes.toString().padLeft(2, '0')}:$seconds'
      : '$minutes:$seconds';
}

class CallDoctorHeaderWidget extends StatelessWidget {
  final EmergencyDoctorModel doctor;

  const CallDoctorHeaderWidget({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    final String url = doctor.avatarUrl?.trim() ?? '';
    final double size = 112.r;
    final Widget placeholder = Container(
      width: size,
      height: size,
      color: AppColors.colorSecondary,
      child: Icon(
        Icons.person_outline_rounded,
        color: AppColors.colorPrimary,
        size: 52.r,
      ),
    );

    return Column(
      children: [
        ClipOval(
          child: url.isEmpty
              ? placeholder
              : CachedNetworkImage(
                  imageUrl: url,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => placeholder,
                  errorWidget: (context, url, error) => placeholder,
                ),
        ),
        SizedBox(height: 16.h),
        Text(
          doctor.name,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.buttonBlackTextColor,
          ),
        ),
        if (doctor.title.isNotEmpty) ...[
          SizedBox(height: 4.h),
          Text(
            doctor.title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
          ),
        ],
      ],
    );
  }
}

/// Shown while ringing and while fetching the Zego token.
class CallRingingView extends StatelessWidget {
  final EmergencyDoctorModel doctor;
  final bool isConnecting;
  final VoidCallback onCancel;

  const CallRingingView({
    super.key,
    required this.doctor,
    required this.isConnecting,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        children: [
          const Spacer(),
          CallDoctorHeaderWidget(doctor: doctor),
          SizedBox(height: 32.h),
          const LoaderWidget(),
          SizedBox(height: 16.h),
          Text(
            context.translate(
              isConnecting
                  ? LocalizationKeys.connectingCall
                  : LocalizationKeys.callingDoctor,
            ),
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.colorPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            context.translate(LocalizationKeys.callWaitingHint),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.sp, color: AppColors.labelSubtitle),
          ),
          const Spacer(),
          AppElevatedButton.withTitleAndIcon(
            key: const ValueKey('cancel_call_button'),
            title: context.translate(LocalizationKeys.cancelCall),
            icon: const Icon(
              Icons.call_end_rounded,
              color: AppColors.buttonWhiteTextColor,
            ),
            color: AppColors.redButtonColor,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}

/// A message with a primary and an optional secondary action.
class CallMessageView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const CallMessageView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        children: [
          const Spacer(),
          Container(
            padding: EdgeInsets.all(20.r),
            decoration: const BoxDecoration(
              color: AppColors.warningBannerBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44.r, color: AppColors.redButtonColor),
          ),
          SizedBox(height: 24.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.buttonBlackTextColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
          ),
          const Spacer(),
          AppElevatedButton.withTitle(
            title: primaryLabel,
            color: AppColors.colorPrimary,
            onPressed: onPrimary,
          ),
          if (secondaryLabel != null && onSecondary != null) ...[
            SizedBox(height: 12.h),
            AppOutlinedButton(
              onPressed: onSecondary,
              borderColor: AppColors.colorPrimary,
              textColor: AppColors.colorPrimary,
              child: Text(secondaryLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class CallFailedView extends StatelessWidget {
  final EmergencyCallFailedState state;
  final VoidCallback onTryAgain;
  final VoidCallback onChooseAnotherDoctor;

  const CallFailedView({
    super.key,
    required this.state,
    required this.onTryAgain,
    required this.onChooseAnotherDoctor,
  });

  String _message(BuildContext context) {
    final String? key = switch (state.failure) {
      EmergencyCallFailure.rejected => LocalizationKeys.callRejectedMessage,
      EmergencyCallFailure.missed => LocalizationKeys.callMissedMessage,
      EmergencyCallFailure.cancelled => LocalizationKeys.callCancelledMessage,
      EmergencyCallFailure.alreadyActive =>
        LocalizationKeys.callAlreadyActiveMessage,
      EmergencyCallFailure.doctorNotEligible =>
        LocalizationKeys.doctorNotEligibleMessage,
      EmergencyCallFailure.tokenUnavailable =>
        LocalizationKeys.callTokenUnavailableMessage,
      EmergencyCallFailure.connectionFailed =>
        LocalizationKeys.callConnectionFailedMessage,
      EmergencyCallFailure.other => null,
    };
    if (key != null) return context.translate(key);
    final String message = state.errorMessage ?? '';
    if (message.isEmpty) {
      return context.translate(LocalizationKeys.callConnectionFailedMessage);
    }
    return state.isLocalizationKey ? context.translate(message) : message;
  }

  @override
  Widget build(BuildContext context) {
    // Retrying the same doctor won't help here.
    final bool canRetry =
        state.failure != EmergencyCallFailure.doctorNotEligible &&
        state.failure != EmergencyCallFailure.alreadyActive;
    return CallMessageView(
      icon: Icons.phone_missed_rounded,
      title: context.translate(LocalizationKeys.callFailedTitle),
      message: _message(context),
      primaryLabel: context.translate(
        canRetry
            ? LocalizationKeys.tryAgain
            : LocalizationKeys.chooseAnotherDoctor,
      ),
      onPrimary: canRetry ? onTryAgain : onChooseAnotherDoctor,
      secondaryLabel: canRetry
          ? context.translate(LocalizationKeys.chooseAnotherDoctor)
          : null,
      onSecondary: canRetry ? onChooseAnotherDoctor : null,
    );
  }
}

/// Call summary with an optional doctor review.
class CallEndedView extends StatefulWidget {
  final EmergencyDoctorModel doctor;
  final EmergencyCallEndedState state;
  final void Function(int rating, String comment) onSubmitReview;
  final VoidCallback onClose;

  const CallEndedView({
    super.key,
    required this.doctor,
    required this.state,
    required this.onSubmitReview,
    required this.onClose,
  });

  @override
  State<CallEndedView> createState() => _CallEndedViewState();
}

class _CallEndedViewState extends State<CallEndedView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _commentController = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_rating == 0 || !(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmitReview(_rating, _commentController.text.trim());
  }

  String? _validateComment(String? value) {
    final int length = value?.trim().length ?? 0;
    if (length < SubmitReviewSendModel.minCommentLength ||
        length > SubmitReviewSendModel.maxCommentLength) {
      return context.translate(LocalizationKeys.reviewCommentLengthError);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final EmergencyCallReviewStatus status = widget.state.reviewStatus;
    final bool isSubmitting = status == EmergencyCallReviewStatus.submitting;
    final bool isReviewDone =
        status == EmergencyCallReviewStatus.submitted ||
        status == EmergencyCallReviewStatus.alreadySubmitted;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 16.h),
          CallDoctorHeaderWidget(doctor: widget.doctor),
          SizedBox(height: 24.h),
          Text(
            context.translate(LocalizationKeys.callEndedTitle),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.buttonBlackTextColor,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            context
                .translate(LocalizationKeys.callDuration)
                .replaceAll(
                  '{duration}',
                  formatCallDuration(widget.state.call.durationInSeconds),
                ),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.sp, color: AppColors.labelSubtitle),
          ),
          SizedBox(height: 32.h),
          if (isReviewDone)
            _buildReviewDoneMessage(context, status)
          else
            _buildReviewForm(context, isSubmitting),
        ],
      ),
    );
  }

  Widget _buildReviewDoneMessage(
    BuildContext context,
    EmergencyCallReviewStatus status,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 48.r,
          color: AppColors.colorPrimary,
        ),
        SizedBox(height: 12.h),
        Text(
          context.translate(
            status == EmergencyCallReviewStatus.submitted
                ? LocalizationKeys.reviewSubmittedMessage
                : LocalizationKeys.reviewAlreadySubmittedMessage,
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15.sp,
            color: AppColors.buttonBlackTextColor,
          ),
        ),
        SizedBox(height: 32.h),
        AppElevatedButton.withTitle(
          title: context.translate(LocalizationKeys.done),
          color: AppColors.colorPrimary,
          onPressed: widget.onClose,
        ),
      ],
    );
  }

  Widget _buildReviewForm(BuildContext context, bool isSubmitting) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .translate(LocalizationKeys.rateDoctorTitle)
                .replaceAll('{doctor}', widget.doctor.name),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.buttonBlackTextColor,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int star = 1; star <= 5; star++)
                IconButton(
                  key: ValueKey('review_star_$star'),
                  onPressed: isSubmitting
                      ? null
                      : () => setState(() => _rating = star),
                  icon: Icon(
                    star <= _rating
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 36.r,
                    color: AppColors.badgeYellow,
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),
          AppTextFormField(
            key: const ValueKey('review_comment_field'),
            controller: _commentController,
            hintText: context.translate(LocalizationKeys.reviewCommentHint),
            requiredTitle: false,
            enable: !isSubmitting,
            maxLines: 4,
            maxLength: SubmitReviewSendModel.maxCommentLength,
            textInputAction: TextInputAction.done,
            validator: _validateComment,
          ),
          SizedBox(height: 24.h),
          isSubmitting
              ? const Center(child: LoaderWidget())
              : AppElevatedButton.withTitle(
                  key: const ValueKey('submit_review_button'),
                  title: context.translate(LocalizationKeys.submitReview),
                  color: AppColors.colorPrimary,
                  onPressed: _rating == 0 ? null : _submit,
                ),
          SizedBox(height: 12.h),
          AppOutlinedButton(
            onPressed: isSubmitting ? null : widget.onClose,
            borderColor: AppColors.colorPrimary,
            textColor: AppColors.colorPrimary,
            child: Text(context.translate(LocalizationKeys.skip)),
          ),
        ],
      ),
    );
  }
}
