import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_repository.dart';

class GetCheckInHistoryUseCase {
  final CheckInRepository _repository;
  const new({required this._repository});

  static const int monthsBack = 3;

  Future<List<CheckIn>> execute(String olderAdultId, DateTime now) async {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime from = DateTime(
      today.year,
      today.month - monthsBack,
      today.day,
    );
    final Future<CheckIn?> loadingToday = _repository.getTodayCheckIn(
      olderAdultId,
    );
    final List<CheckIn> checkIns = await _repository.getCheckIns(
      olderAdultId,
      from,
      today,
    );
    final CheckIn? todayCheckIn = await loadingToday;
    return [
        for (final CheckIn checkIn in checkIns)
          if (checkIn.id == todayCheckIn?.id) todayCheckIn! else checkIn,
      ].where((checkIn) => !checkIn.isWaiting).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }
}
