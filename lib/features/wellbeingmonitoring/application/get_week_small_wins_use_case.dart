import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win_repository.dart';

class GetWeekSmallWinsUseCase {
  final SmallWinRepository _repository;
  const new({required this._repository});

  Future<List<SmallWin>> execute(String olderAdultId, DateTime now) async {
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime monday = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final List<SmallWin> smallWins = await _repository.getSmallWins(
      olderAdultId,
      monday,
      today,
    );
    return smallWins..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
  }
}
