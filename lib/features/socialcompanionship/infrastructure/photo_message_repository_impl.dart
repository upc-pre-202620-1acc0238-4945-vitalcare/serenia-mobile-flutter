import 'dart:io';

import 'package:http_parser/http_parser.dart';
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_message_repository.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_not_supported_exception.dart';
import 'package:serenia_app/features/socialcompanionship/domain/photo_too_large_exception.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/photo_message_dto.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/photo_messages_api.dart';

class PhotoMessageRepositoryImpl implements PhotoMessageRepository {
  final PhotoMessagesApi _api;
  const new({required this._api});

  @override
  Future<List<PhotoMessage>> getPhotoMessages(String careCircleId) async {
    final List<PhotoMessageDto> dtos = await _api.getPhotoMessages(
      careCircleId,
    );
    return dtos.map(_toPhotoMessage).toList()
      ..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  }

  @override
  Future<PhotoMessage> sendPhoto(String careCircleId, List<int> bytes) async {
    final MediaType? contentType = _imageType(bytes);
    if (contentType == null) {
      throw const PhotoNotSupportedException();
    }
    final PhotoMessageDto draft;
    try {
      draft = await _api.uploadPhoto(careCircleId, bytes, contentType);
    } on ApiException catch (e) {
      if (e.statusCode == HttpStatus.unsupportedMediaType) {
        throw const PhotoNotSupportedException();
      }
      if (e.statusCode == HttpStatus.requestEntityTooLarge) {
        throw const PhotoTooLargeException();
      }
      rethrow;
    }
    try {
      return _toPhotoMessage(await _api.sharePhoto(careCircleId, draft.id));
    } catch (_) {
      try {
        await _api.discardPhoto(careCircleId, draft.id);
      } catch (_) {}
      rethrow;
    }
  }

  MediaType? _imageType(List<int> bytes) {
    if (bytes.length > 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return MediaType('image', 'jpeg');
    }
    if (bytes.length > 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return MediaType('image', 'png');
    }
    return null;
  }

  PhotoMessage _toPhotoMessage(PhotoMessageDto dto) {
    return PhotoMessage(
      id: dto.id,
      careCircleId: dto.careCircleId,
      senderId: dto.senderId,
      mediaUrl: '${ApiConstants.host}${dto.mediaUrl}',
      sentAt: DateTime.parse(dto.sentAt ?? dto.createdAt).toLocal(),
      viewed: dto.viewed,
    );
  }
}
