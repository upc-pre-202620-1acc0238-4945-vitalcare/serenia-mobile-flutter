import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/core/api_headers.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/wellbeing_suggestion_dto.dart';

class WellbeingSuggestionsApi {
  final SessionStorage _storage;
  const new({required this._storage});

  static const String suggestionsUrl =
      '${ApiConstants.baseUrl}/wellbeing-suggestions';

  Future<Map<String, String>> _headers() async {
    return ApiHeaders.json(token: await _storage.getToken());
  }

  dynamic _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<WellbeingSuggestionDto>> getActiveSuggestions(
    String olderAdultId,
  ) async {
    final http.Response response = await http.get(
      Uri.parse('$suggestionsUrl?olderAdultId=$olderAdultId'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = _decode(response);
      return jsons
          .map((json) => WellbeingSuggestionDto.fromJson(json))
          .toList();
    }
    throw ApiException.fromResponse(response);
  }

  Future<WellbeingSuggestionDto> dismiss(
    String olderAdultId,
    String suggestionId,
  ) async {
    final http.Response response = await http.post(
      Uri.parse(
        '$suggestionsUrl/$suggestionId/dismiss?olderAdultId=$olderAdultId',
      ),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      return WellbeingSuggestionDto.fromJson(_decode(response));
    }
    throw ApiException.fromResponse(response);
  }
}
