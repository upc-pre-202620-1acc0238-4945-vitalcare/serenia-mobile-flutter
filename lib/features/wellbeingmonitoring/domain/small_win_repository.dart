import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win.dart';

abstract class SmallWinRepository {
  Future<List<SmallWin>> getSmallWins(
    String olderAdultId,
    DateTime from,
    DateTime to,
  );
}
