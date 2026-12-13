import 'package:app_health/apis/_base/dio_api_manager.dart';
import 'package:app_health/features/my_requests/data/datasources/my_requests_api_manager.dart';
import 'package:app_health/features/my_requests/data/repository/mock_my_requests_repository.dart';
import 'package:app_health/features/my_requests/data/repository/my_requests_repository.dart';
import 'package:app_health/features/my_requests/domain/repositories/base_my_requests_repository.dart';
import 'package:get_it/get_it.dart';

/// TEMPORARY: `true` serves in-memory mock requests (a pharmacy already
/// replied) so the flow can be previewed. Set to `false` to use the API.
const bool kUseMockMyRequests = false;

final MockMyRequestsRepository _mockRepository = MockMyRequestsRepository();

/// Repository used by the my-requests screens. The mock is a singleton so
/// confirming / cancelling is remembered across screens.
BaseMyRequestsRepository createMyRequestsRepository() {
  if (kUseMockMyRequests) return _mockRepository;
  return MyRequestsRepository(MyRequestsApiManager(GetIt.I<DioApiManager>()));
}
