import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/core/api_headers.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/dailycheckin/infrastructure/remote/check_in_dto.dart';

class CheckInsApi {
  final SessionStorage _storage;
  const new({required this._storage});

  static const String checkInsUrl = '${ApiConstants.baseUrl}/check-ins';

  Future<Map<String, String>> _headers() async {
    return ApiHeaders.json(token: await _storage.getToken());
  }

  dynamic _decode(http.Response response) {
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<CheckInDto?> getTodayCheckIn(String olderAdultId) async {
    final http.Response response = await http.get(
      Uri.parse('$checkInsUrl/today?olderAdultId=$olderAdultId'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      return CheckInDto.fromJson(_decode(response));
    }
    if (response.statusCode == HttpStatus.notFound) return null;
    throw ApiException.fromResponse(response);
  }

  Future<List<CheckInDto>> getCheckIns(
    String olderAdultId,
    String from,
    String to,
  ) async {
    final http.Response response = await http.get(
      Uri.parse('$checkInsUrl?olderAdultId=$olderAdultId&from=$from&to=$to'),
      headers: await _headers(),
    );

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = _decode(response);
      return jsons.map((json) => CheckInDto.fromJson(json)).toList();
    }
    throw ApiException.fromResponse(response);
  }
}
