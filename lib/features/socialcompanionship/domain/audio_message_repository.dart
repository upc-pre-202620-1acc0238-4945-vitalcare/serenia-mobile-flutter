import 'dart:typed_data';

import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';

abstract class AudioMessageRepository {
  Future<List<AudioMessage>> getAudioMessages(String careCircleId);
  Future<Uint8List> getAudioFile(AudioMessage audio);
  Future<AudioMessage> markAsPlayed(AudioMessage audio);
}
