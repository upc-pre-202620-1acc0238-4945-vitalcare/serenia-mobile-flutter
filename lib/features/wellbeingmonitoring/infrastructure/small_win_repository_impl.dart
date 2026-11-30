import 'package:intl/intl.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win_repository.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/small_win_dto.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/small_wins_api.dart';

class SmallWinRepositoryImpl implements SmallWinRepository {
  final SmallWinsApi _api;
  const new({required this._api});

  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');

  @override
  Future<List<SmallWin>> getSmallWins(
    String olderAdultId,
    DateTime from,
    DateTime to,
  ) async {
    final List<SmallWinDto> dtos = await _api.getSmallWins(
      olderAdultId,
      _apiDate.format(from),
      _apiDate.format(to),
    );
    return dtos.map(_toSmallWin).toList();
  }

  SmallWin _toSmallWin(SmallWinDto dto) {
    return SmallWin(
      id: dto.id,
      olderAdultId: dto.olderAdultId,
      checkInId: dto.checkInId,
      description: dto.description,
      recordedAt: DateTime.parse(dto.recordedAt).toLocal(),
    );
  }
}
