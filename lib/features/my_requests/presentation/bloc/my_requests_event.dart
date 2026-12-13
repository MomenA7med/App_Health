part of 'my_requests_bloc.dart';

abstract class MyRequestsEvent extends Equatable {
  const MyRequestsEvent();

  @override
  List<Object?> get props => [identityHashCode(this)];
}

class GetMyRequestsEvent extends MyRequestsEvent {
  final MyRequestsSendModel sendModel;

  const GetMyRequestsEvent(this.sendModel);
}
