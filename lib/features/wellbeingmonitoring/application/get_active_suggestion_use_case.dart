import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion_repository.dart';

class GetActiveSuggestionUseCase {
  final WellbeingSuggestionRepository _repository;
  const new({required this._repository});

  Future<WellbeingSuggestion?> execute(String olderAdultId) async {
    final List<WellbeingSuggestion> suggestions = await _repository
        .getActiveSuggestions(olderAdultId);
    if (suggestions.isEmpty) return null;
    return suggestions.reduce(
      (latest, suggestion) =>
          suggestion.issuedAt.isAfter(latest.issuedAt) ? suggestion : latest,
    );
  }
}
