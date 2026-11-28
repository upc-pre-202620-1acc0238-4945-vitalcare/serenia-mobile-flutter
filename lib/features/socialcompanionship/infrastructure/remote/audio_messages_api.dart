import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/core/api_headers.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/audio_message_dto.dart';

class AudioMessagesApi {
  final SessionStorage _storage;
  const new({required this._storage});

  static const String careCirclesUrl = '${ApiConstants.baseUrl}/care-circles';

  Future<Map<String, String>> _headers() async {
    return ApiHeaders.json(token: await _storage.getToken());
  }

  String _audioMessagesUrl(String careCircleId) {
    return '$careCirclesUrl/$careCircleId/audio-messages';
  }

  Future<List<AudioMessageDto>> getAudioMessages(String careCircleId) async {
    final http.Response response = await http.get(
      Uri.parse(_audioMessagesUrl(careCircleId)),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = jsonDecode(utf8.decode(response.bodyBytes));
      return jsons.map((json) => AudioMessageDto.fromJson(json)).toList();
    }
    throw ApiException.fromResponse(response);
  }

  Future<Uint8List> getAudioFile(String mediaUrl) async {
    final String? token = await _storage.getToken();
    final http.Response response = await http.get(
      Uri.parse(mediaUrl),
      headers: {
        'Accept-Language': ApiHeaders.language,
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == HttpStatus.ok) {
      return response.bodyBytes;
    }
    throw ApiException.fromResponse(response);
  }

  Future<AudioMessageDto> play(
    String careCircleId,
    String audioMessageId,
  ) async {
    final http.Response response = await http.post(
      Uri.parse('${_audioMessagesUrl(careCircleId)}/$audioMessageId/play'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      return AudioMessageDto.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)),
      );
    }
    throw ApiException.fromResponse(response);
  }
}
