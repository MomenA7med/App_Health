part of 'my_requests_bloc.dart';

abstract class MyRequestsState extends Equatable {
  @override
  List<Object?> get props => [identityHashCode(this)];
}

class MyRequestsInitialState extends MyRequestsState {}

class MyRequestsLoadingState extends MyRequestsState {}

class MyRequestsPagingLoadingState extends MyRequestsState {}

class MyRequestsLoadedState extends MyRequestsState {
  final MyRequestsResponseModel response;

  MyRequestsLoadedState(this.response);
}

class MyRequestsErrorState extends MyRequestsState {
  final String errorMessage;
  final bool isLocalizationKey;

  MyRequestsErrorState(this.errorMessage, this.isLocalizationKey);
}
