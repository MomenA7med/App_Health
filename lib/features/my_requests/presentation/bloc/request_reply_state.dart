part of 'request_reply_bloc.dart';

abstract class RequestReplyState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class RequestReplyLoadingState extends RequestReplyState {}

class RequestReplyLoadedState extends RequestReplyState {
  final RequestReplyModel reply;

  RequestReplyLoadedState(this.reply);
}

class RequestReplyErrorState extends RequestReplyState {
  final String errorMessage;
  final bool isLocalizationKey;

  RequestReplyErrorState(this.errorMessage, this.isLocalizationKey);
}

class RequestConfirmingState extends RequestReplyState {}

class RequestConfirmedState extends RequestReplyState {
  final RequestConfirmationModel confirmation;

  RequestConfirmedState(this.confirmation);
}

class RequestConfirmErrorState extends RequestReplyState {
  final String errorMessage;
  final bool isLocalizationKey;

  RequestConfirmErrorState(this.errorMessage, this.isLocalizationKey);
}
