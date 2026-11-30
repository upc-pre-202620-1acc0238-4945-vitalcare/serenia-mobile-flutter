import 'dart:typed_data';

abstract class VoiceMessagePlayer {
  Stream<Duration> get positions;
  Stream<bool> get playingChanges;
  Stream<void> get completions;
  Future<Duration?> open(String audioId, Uint8List bytes);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> dispose();
}
