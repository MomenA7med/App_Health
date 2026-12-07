part of 'emergency_call_bloc.dart';

enum EmergencyCallFailure {
  rejected,
  missed,
  cancelled,
  alreadyActive,
  doctorNotEligible,
  tokenUnavailable,
  connectionFailed,

  /// Uses the server or network message in the state.
  other,
}

enum EmergencyCallReviewStatus { idle, submitting, submitted, alreadySubmitted }

sealed class EmergencyCallState extends Equatable {
  const EmergencyCallState();

  @override
  List<Object?> get props => [];
}

/// Checking permissions and creating the call.
class EmergencyCallPreparingState extends EmergencyCallState {
  const EmergencyCallPreparingState();
}

class EmergencyCallPermissionDeniedState extends EmergencyCallState {
  const EmergencyCallPermissionDeniedState();
}

/// Waiting for the doctor to answer.
class EmergencyCallRingingState extends EmergencyCallState {
  final CallDetailModel call;

  const EmergencyCallRingingState(this.call);

  @override
  List<Object?> get props => [call];
}

/// The doctor accepted; fetching the Zego token.
class EmergencyCallConnectingState extends EmergencyCallState {
  final CallDetailModel call;

  const EmergencyCallConnectingState(this.call);

  @override
  List<Object?> get props => [call];
}

class EmergencyCallInCallState extends EmergencyCallState {
  final CallDetailModel call;
  final CallTokenModel token;

  /// The doctor dropped out of the room but hasn't ended the call.
  final bool isDoctorDisconnected;

  const EmergencyCallInCallState({
    required this.call,
    required this.token,
    this.isDoctorDisconnected = false,
  });

  EmergencyCallInCallState copyWith({bool? isDoctorDisconnected}) {
    return EmergencyCallInCallState(
      call: call,
      token: token,
      isDoctorDisconnected: isDoctorDisconnected ?? this.isDoctorDisconnected,
    );
  }

  @override
  List<Object?> get props => [call, token, isDoctorDisconnected];
}

class EmergencyCallEndedState extends EmergencyCallState {
  final CallDetailModel call;
  final EmergencyCallReviewStatus reviewStatus;

  /// Set when submitting the review failed.
  final String? reviewErrorMessage;
  final bool isReviewErrorLocalizationKey;

  const EmergencyCallEndedState({
    required this.call,
    this.reviewStatus = EmergencyCallReviewStatus.idle,
    this.reviewErrorMessage,
    this.isReviewErrorLocalizationKey = false,
  });

  EmergencyCallEndedState copyWith({
    required EmergencyCallReviewStatus reviewStatus,
    String? reviewErrorMessage,
    bool isReviewErrorLocalizationKey = false,
  }) {
    return EmergencyCallEndedState(
      call: call,
      reviewStatus: reviewStatus,
      reviewErrorMessage: reviewErrorMessage,
      isReviewErrorLocalizationKey: isReviewErrorLocalizationKey,
    );
  }

  @override
  List<Object?> get props => [
    call,
    reviewStatus,
    reviewErrorMessage,
    isReviewErrorLocalizationKey,
  ];
}

class EmergencyCallFailedState extends EmergencyCallState {
  final EmergencyCallFailure failure;
  final String? errorMessage;
  final bool isLocalizationKey;

  const EmergencyCallFailedState(
    this.failure, {
    this.errorMessage,
    this.isLocalizationKey = false,
  });

  factory EmergencyCallFailedState.fromError(ErrorApiModel error) {
    return EmergencyCallFailedState(
      EmergencyCallFailure.other,
      errorMessage: error.message,
      isLocalizationKey: error.isMessageLocalizationKey,
    );
  }

  @override
  List<Object?> get props => [failure, errorMessage, isLocalizationKey];
}

/// The patient cancelled; the screen should close.
class EmergencyCallClosedState extends EmergencyCallState {
  const EmergencyCallClosedState();
}
