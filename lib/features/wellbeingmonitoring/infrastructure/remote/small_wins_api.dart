import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:serenia_app/core/api_constants.dart';
import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/core/api_headers.dart';
import 'package:serenia_app/core/session_storage.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/small_win_dto.dart';

class SmallWinsApi {
  final SessionStorage _storage;
  const new({required this._storage});

  static const String smallWinsUrl = '${ApiConstants.baseUrl}/small-wins';

  Future<List<SmallWinDto>> getSmallWins(
    String olderAdultId,
    String from,
    String to,
  ) async {
    final http.Response response = await http.get(
      Uri.parse('$smallWinsUrl?olderAdultId=$olderAdultId&from=$from&to=$to'),
      headers: ApiHeaders.json(token: await _storage.getToken()),
    );

    if (response.statusCode == HttpStatus.ok) {
      final List jsons = jsonDecode(utf8.decode(response.bodyBytes));
      return jsons.map((json) => SmallWinDto.fromJson(json)).toList();
    }
    throw ApiException.fromResponse(response);
  }
}
