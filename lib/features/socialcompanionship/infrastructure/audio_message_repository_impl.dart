import 'dart:typed_data';

import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/audio_message_repository.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/audio_message_dto.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/audio_messages_api.dart';

class AudioMessageRepositoryImpl implements AudioMessageRepository {
  final AudioMessagesApi _api;
  new({required this._api});

  final Map<String, Uint8List> _cachedFiles = {};

  @override
  Future<List<AudioMessage>> getAudioMessages(String careCircleId) async {
    final List<AudioMessageDto> dtos = await _api.getAudioMessages(
      careCircleId,
    );
    return dtos.map(_toAudioMessage).toList()
      ..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  }

  @override
  Future<Uint8List> getAudioFile(AudioMessage audio) async {
    final Uint8List? cached = _cachedFiles[audio.id];
    if (cached != null) return cached;
    final Uint8List bytes = await _api.getAudioFile(audio.mediaUrl);
    _cachedFiles[audio.id] = bytes;
    return bytes;
  }

  @override
  Future<AudioMessage> markAsPlayed(AudioMessage audio) async {
    final AudioMessageDto dto = await _api.play(audio.careCircleId, audio.id);
    return _toAudioMessage(dto);
  }

  AudioMessage _toAudioMessage(AudioMessageDto dto) {
    return AudioMessage(
      id: dto.id,
      careCircleId: dto.careCircleId,
      senderId: dto.senderId,
      duration: Duration(seconds: dto.durationSeconds),
      mediaUrl: '${ApiConstants.host}${dto.mediaUrl}',
      sentAt: DateTime.parse(dto.sentAt ?? dto.createdAt).toLocal(),
      played: dto.played,
    );
  }
}
