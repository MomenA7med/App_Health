import 'package:app_health/features/emergency_call/data/models/call_detail_model.dart';
import 'package:app_health/features/emergency_call/domain/repositories/base_emergency_call_repository.dart';

/// The call actions shared by both sides, plus the ones only a doctor has.
abstract class BaseDoctorCallRepository implements BaseEmergencyCallRepository {
  Future<CallDetailModel> acceptCall(String callId);

  Future<CallDetailModel> rejectCall(String callId);

  Future<List<CallDetailModel>> getMyCalls(CallStatus status);
}
