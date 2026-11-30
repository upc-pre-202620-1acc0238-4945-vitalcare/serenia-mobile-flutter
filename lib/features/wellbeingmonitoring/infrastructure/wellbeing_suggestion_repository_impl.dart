import 'dart:io';

import 'package:serenia_app/core/api_exception.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/suggestion_not_active_exception.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion_repository.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/wellbeing_suggestion_dto.dart';
import 'package:serenia_app/features/wellbeingmonitoring/infrastructure/remote/wellbeing_suggestions_api.dart';

class WellbeingSuggestionRepositoryImpl
    implements WellbeingSuggestionRepository {
  final WellbeingSuggestionsApi _api;
  const new({required this._api});

  static const int defaultConsecutiveDays = 3;
  static final RegExp _days = RegExp(r'(\d+)\s+días');

  @override
  Future<List<WellbeingSuggestion>> getActiveSuggestions(
    String olderAdultId,
  ) async {
    final List<WellbeingSuggestionDto> dtos = await _api.getActiveSuggestions(
      olderAdultId,
    );
    return dtos
        .where((dto) => dto.status == 'ACTIVE')
        .map(_toSuggestion)
        .toList();
  }

  @override
  Future<void> dismiss(WellbeingSuggestion suggestion) async {
    try {
      await _api.dismiss(suggestion.olderAdultId, suggestion.id);
    } on ApiException catch (e) {
      if (e.statusCode == HttpStatus.conflict) {
        throw const SuggestionNotActiveException();
      }
      rethrow;
    }
  }

  WellbeingSuggestion _toSuggestion(WellbeingSuggestionDto dto) {
    final String? days = _days.firstMatch(dto.message)?.group(1);
    return WellbeingSuggestion(
      id: dto.id,
      olderAdultId: dto.olderAdultId,
      message: dto.message,
      consecutiveDays: int.tryParse(days ?? '') ?? defaultConsecutiveDays,
      issuedAt: DateTime.parse(dto.issuedAt).toLocal(),
    );
  }
}
