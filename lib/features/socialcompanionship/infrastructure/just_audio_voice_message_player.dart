import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:serenia_app/features/socialcompanionship/domain/voice_message_player.dart';

class JustAudioVoiceMessagePlayer implements VoiceMessagePlayer {
  final AudioPlayer _player = AudioPlayer();

  static const String _mimeType = 'audio/mp4';

  @override
  Stream<Duration> get positions => _player.positionStream;

  @override
  Stream<bool> get playingChanges => _player.playingStream;

  @override
  Stream<void> get completions {
    return _player.processingStateStream
        .where((state) => state == ProcessingState.completed)
        .map((_) {});
  }

  @override
  Future<Duration?> open(String audioId, Uint8List bytes) async {
    if (kIsWeb) {
      return _player.setAudioSource(
        AudioSource.uri(Uri.dataFromBytes(bytes, mimeType: _mimeType)),
      );
    }
    final Directory directory = await getTemporaryDirectory();
    final File file = File('${directory.path}/audio_message_$audioId.m4a');
    if (!await file.exists() || await file.length() != bytes.length) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return _player.setAudioSource(AudioSource.file(file.path));
  }

  @override
  Future<void> play() async {
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
