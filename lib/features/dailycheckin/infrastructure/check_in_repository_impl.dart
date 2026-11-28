import 'package:intl/intl.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_repository.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_status.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';
import 'package:serenia_app/features/dailycheckin/infrastructure/remote/check_in_dto.dart';
import 'package:serenia_app/features/dailycheckin/infrastructure/remote/check_ins_api.dart';

class CheckInRepositoryImpl implements CheckInRepository {
  final CheckInsApi _api;
  const new({required this._api});

  static final DateFormat _apiDate = DateFormat('yyyy-MM-dd');

  @override
  Future<CheckIn?> getTodayCheckIn(String olderAdultId) async {
    final CheckInDto? dto = await _api.getTodayCheckIn(olderAdultId);
    return dto == null ? null : _toCheckIn(dto);
  }

  @override
  Future<List<CheckIn>> getCheckIns(
    String olderAdultId,
    DateTime from,
    DateTime to,
  ) async {
    final List<CheckInDto> dtos = await _api.getCheckIns(
      olderAdultId,
      _apiDate.format(from),
      _apiDate.format(to),
    );
    return dtos.map(_toCheckIn).toList();
  }

  CheckIn _toCheckIn(CheckInDto dto) {
    return CheckIn(
      id: dto.id,
      olderAdultId: dto.olderAdultId,
      date: DateTime.parse(dto.checkDate),
      question: dto.questionText ?? '',
      scheduledFor: DateTime.parse(dto.scheduledFor).toLocal(),
      deadlineAt: DateTime.parse(dto.deadlineAt).toLocal(),
      status: _toStatus(dto.status),
      paused: dto.paused,
      mood: _toMood(dto.mood),
      answeredAt: dto.answeredAt == null
          ? null
          : DateTime.parse(dto.answeredAt!).toLocal(),
    );
  }

  CheckInStatus _toStatus(String status) {
    return switch (status) {
      'ANSWERED' => CheckInStatus.answered,
      'MISSED' => CheckInStatus.missed,
      'SKIPPED' => CheckInStatus.skipped,
      _ => CheckInStatus.pending,
    };
  }

  Mood? _toMood(String? mood) {
    return switch (mood) {
      'VERY_GOOD' || 'GOOD' => Mood.veryWell,
      'NEUTRAL' => Mood.soSo,
      'LOW' || 'VERY_LOW' => Mood.notWell,
      _ => null,
    };
  }
}
