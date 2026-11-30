import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message_repository.dart';

class MarkAudioMessagePlayedUseCase {
  final AudioMessageRepository _repository;
  const new({required this._repository});

  Future<AudioMessage> execute(AudioMessage audio) async {
    if (audio.played) return audio;
    return _repository.markAsPlayed(audio);
  }
}
