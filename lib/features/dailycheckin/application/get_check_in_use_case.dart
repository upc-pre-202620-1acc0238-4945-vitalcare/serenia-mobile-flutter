import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_repository.dart';

class GetCheckInUseCase {
  final CheckInRepository _repository;
  const new({required this._repository});

  Future<CheckIn?> execute(
    String olderAdultId,
    String checkInId,
    DateTime around,
  ) async {
    final DateTime day = DateTime(around.year, around.month, around.day);
    final List<CheckIn> checkIns = await _repository.getCheckIns(
      olderAdultId,
      DateTime(day.year, day.month, day.day - 1),
      day,
    );
    for (final CheckIn checkIn in checkIns) {
      if (checkIn.id == checkInId) return checkIn;
    }
    return null;
  }
}
