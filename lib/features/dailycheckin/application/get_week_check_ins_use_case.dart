import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_repository.dart';

class GetWeekCheckInsUseCase {
  final CheckInRepository _repository;
  const new({required this._repository});

  Future<List<CheckIn>> execute(
    String olderAdultId,
    DateTime now,
    CheckIn? todayCheckIn,
  ) async {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final List<CheckIn> checkIns = await _repository.getCheckIns(
      olderAdultId,
      monday,
      today,
    );
    return [
      for (final CheckIn checkIn in checkIns)
        if (checkIn.id == todayCheckIn?.id) todayCheckIn! else checkIn,
    ];
  }
}
