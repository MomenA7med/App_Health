part of 'request_details_bloc.dart';

abstract class RequestDetailsEvent extends Equatable {
  const RequestDetailsEvent();

  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetRequestDetailsEvent extends RequestDetailsEvent {
  final String requestId;

  const GetRequestDetailsEvent(this.requestId);
}

class CancelRequestEvent extends RequestDetailsEvent {
  final String requestId;

  const CancelRequestEvent(this.requestId);
}
