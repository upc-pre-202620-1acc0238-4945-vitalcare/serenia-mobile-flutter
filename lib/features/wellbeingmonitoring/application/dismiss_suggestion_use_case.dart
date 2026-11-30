import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/wellbeing_suggestion_repository.dart';

class DismissSuggestionUseCase {
  final WellbeingSuggestionRepository _repository;
  const new({required this._repository});

  Future<void> execute(WellbeingSuggestion suggestion) {
    return _repository.dismiss(suggestion);
  }
}
