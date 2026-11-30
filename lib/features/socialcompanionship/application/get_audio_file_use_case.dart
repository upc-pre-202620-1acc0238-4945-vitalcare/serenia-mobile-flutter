import 'dart:typed_data';

import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message_repository.dart';

class GetAudioFileUseCase {
  final AudioMessageRepository _repository;
  const new({required this._repository});

  Future<Uint8List> execute(AudioMessage audio) {
    return _repository.getAudioFile(audio);
  }
}
