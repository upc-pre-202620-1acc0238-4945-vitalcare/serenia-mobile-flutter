import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in_repository.dart';

class GetTodayCheckInUseCase {
  final CheckInRepository _repository;
  const new({required this._repository});

  Future<CheckIn?> execute(String olderAdultId) {
    return _repository.getTodayCheckIn(olderAdultId);
  }
}
