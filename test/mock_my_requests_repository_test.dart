import 'package:app_health/features/my_requests/data/models/my_requests_send_model.dart';
import 'package:app_health/features/my_requests/data/models/request_enums.dart';
import 'package:app_health/features/my_requests/data/repository/mock_my_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'mock: a replied request can be opened, confirmed and not cancelled',
    () async {
      final repo = MockMyRequestsRepository();

      final list = await repo.getMyRequests(const MyRequestsSendModel());
      expect(list.items, hasLength(3));
      expect(list.items.first.status, RequestStatus.hasReplies);
      expect(list.items.first.unreadRepliesCount, 2);

      final searched = await repo.getMyRequests(
        const MyRequestsSendModel(search: 'LB-'),
      );
      expect(searched.items.single.requestType, RequestType.labTest);

      final details = (await repo.getRequestDetails('mock-request-1')).data;
      expect(details.targets.where((t) => t.hasReply), hasLength(2));
      expect(details.canCancel, isTrue);

      final reply = (await repo.getRequestReply(
        'mock-request-1',
        'mock-target-2',
      )).data;
      expect(reply.totalAmount, 180);
      expect(reply.canConfirm, isTrue);

      final confirmation = (await repo.confirmRequestTarget(
        'mock-request-1',
        'mock-target-2',
      )).data;
      expect(confirmation.totalAmount, 180);

      final after = (await repo.getRequestDetails('mock-request-1')).data;
      expect(after.status, RequestStatus.confirmed);
      expect(after.canCancel, isFalse);
      expect(after.targets.every((t) => !t.canConfirm), isTrue);
    },
  );
}
