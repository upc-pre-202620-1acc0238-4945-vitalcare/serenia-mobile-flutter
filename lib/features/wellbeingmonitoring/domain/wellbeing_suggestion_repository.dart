import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion.dart';

abstract class WellbeingSuggestionRepository {
  Future<List<WellbeingSuggestion>> getActiveSuggestions(String olderAdultId);
  Future<void> dismiss(WellbeingSuggestion suggestion);
}
