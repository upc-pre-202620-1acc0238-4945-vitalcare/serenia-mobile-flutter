import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';

abstract class CheckInRepository {
  Future<CheckIn?> getTodayCheckIn(String olderAdultId);
  Future<List<CheckIn>> getCheckIns(
    String olderAdultId,
    DateTime from,
    DateTime to,
  );
}
