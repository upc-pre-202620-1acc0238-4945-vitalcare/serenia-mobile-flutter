import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message_repository.dart';

class SendPhotoMessageUseCase {
  final PhotoMessageRepository _repository;
  const new({required this._repository});

  Future<PhotoMessage> execute(String careCircleId, List<int> bytes) {
    return _repository.sendPhoto(careCircleId, bytes);
  }
}
