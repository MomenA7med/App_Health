part of 'request_details_bloc.dart';

abstract class RequestDetailsState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class RequestDetailsLoadingState extends RequestDetailsState {}

class RequestDetailsLoadedState extends RequestDetailsState {
  final RequestDetailsModel details;

  RequestDetailsLoadedState(this.details);
}

class RequestDetailsErrorState extends RequestDetailsState {
  final String errorMessage;
  final bool isLocalizationKey;

  RequestDetailsErrorState(this.errorMessage, this.isLocalizationKey);
}

class RequestCancellingState extends RequestDetailsState {}

class RequestCancelledState extends RequestDetailsState {
  final RequestCancellationResponseModel response;

  RequestCancelledState(this.response);
}

class RequestCancelErrorState extends RequestDetailsState {
  final String errorMessage;
  final bool isLocalizationKey;

  RequestCancelErrorState(this.errorMessage, this.isLocalizationKey);
}
