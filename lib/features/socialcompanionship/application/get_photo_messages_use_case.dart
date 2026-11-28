import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message_repository.dart';

class GetPhotoMessagesUseCase {
  final PhotoMessageRepository _repository;
  const new({required this._repository});

  Future<List<PhotoMessage>> execute(String careCircleId) {
    return _repository.getPhotoMessages(careCircleId);
  }
}
