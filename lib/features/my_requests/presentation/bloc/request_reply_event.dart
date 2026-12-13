part of 'request_reply_bloc.dart';

abstract class RequestReplyEvent extends Equatable {
  const RequestReplyEvent();

  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetRequestReplyEvent extends RequestReplyEvent {
  final RequestTargetParams params;

  const GetRequestReplyEvent(this.params);
}

class ConfirmRequestReplyEvent extends RequestReplyEvent {
  final RequestTargetParams params;

  const ConfirmRequestReplyEvent(this.params);
}
