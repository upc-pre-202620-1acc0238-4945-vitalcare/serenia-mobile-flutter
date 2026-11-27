import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message_repository.dart';

class GetAudioMessagesUseCase {
  final AudioMessageRepository _repository;
  const new({required this._repository});

  Future<List<AudioMessage>> execute(String careCircleId) {
    return _repository.getAudioMessages(careCircleId);
  }
}
