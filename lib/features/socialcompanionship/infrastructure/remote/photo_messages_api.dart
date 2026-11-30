import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/core/api_headers.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/socialcompanionship/infrastructure/remote/photo_message_dto.dart';

class PhotoMessagesApi {
  final SessionStorage _storage;
  const new({required this._storage});

  static const String careCirclesUrl = '${ApiConstants.baseUrl}/care-circles';

  Future<Map<String, String>> _headers() async {
    return ApiHeaders.json(token: await _storage.getToken());
  }

  String _photoMessagesUrl(String careCircleId) {
    return '$careCirclesUrl/$careCircleId/photo-messages';
  }

  PhotoMessageDto _decode(http.Response response) {
    return PhotoMessageDto.fromJson(
      jsonDecode(utf8.decode(response.bodyBytes)),
    );
  }

  Future<List<PhotoMessageDto>> getPhotoMessages(String careCircleId) async {
    final http.Response response = await http.get(
      Uri.parse(_photoMessagesUrl(careCircleId)),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = jsonDecode(utf8.decode(response.bodyBytes));
      return jsons.map((json) => PhotoMessageDto.fromJson(json)).toList();
    }
    throw ApiException.fromResponse(response);
  }

  Future<PhotoMessageDto> uploadPhoto(
    String careCircleId,
    List<int> bytes,
    MediaType contentType,
  ) async {
    final String? token = await _storage.getToken();
    final http.MultipartRequest request =
        http.MultipartRequest(
            'POST',
            Uri.parse(_photoMessagesUrl(careCircleId)),
          )
          ..headers.addAll({
            'Accept': 'application/json',
            'Accept-Language': ApiHeaders.language,
            if (token != null) 'Authorization': 'Bearer $token',
          })
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: 'photo.${contentType.subtype}',
              contentType: contentType,
            ),
          );
    final http.Response response = await http.Response.fromStream(
      await request.send(),
    );

    if (response.statusCode == HttpStatus.created) {
      return _decode(response);
    }
    throw ApiException.fromResponse(response);
  }

  Future<PhotoMessageDto> sharePhoto(
    String careCircleId,
    String photoMessageId,
  ) async {
    final http.Response response = await http.post(
      Uri.parse('${_photoMessagesUrl(careCircleId)}/$photoMessageId/share'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      return _decode(response);
    }
    throw ApiException.fromResponse(response);
  }

  Future<void> discardPhoto(String careCircleId, String photoMessageId) async {
    final http.Response response = await http.delete(
      Uri.parse('${_photoMessagesUrl(careCircleId)}/$photoMessageId'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.noContent) return;
    throw ApiException.fromResponse(response);
  }
}
