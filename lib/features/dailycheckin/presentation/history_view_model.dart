import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:serenia_app/core/error_messages.dart';
import 'package:serenia_app/features/dailycheckin/application/get_check_in_history_use_case.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';

enum HistoryFilter {
  all('Todos', null),
  veryWell('Muy bien', Mood.veryWell),
  soSo('Más o menos', Mood.soSo),
  notWell('No tan bien', Mood.notWell);

  final String label;
  final Mood? mood;

  const HistoryFilter(this.label, this.mood);
}

class HistoryWeek {
  final DateTime start;
  final List<CheckIn> checkIns;

  const new({required this.start, required this.checkIns});
}

class HistoryState {
  final bool loading;
  final String? loadError;
  final List<CheckIn> checkIns;
  final HistoryFilter filter;

  const new({
    this.loading = true,
    this.loadError,
    this.checkIns = const [],
    this.filter = HistoryFilter.all,
  });

  List<CheckIn> get filtered {
    final Mood? mood = filter.mood;
    if (mood == null) return checkIns;
    return checkIns.where((checkIn) => checkIn.mood == mood).toList();
  }

  List<HistoryWeek> get weeks {
    final List<HistoryWeek> weeks = [];
    for (final CheckIn checkIn in filtered) {
      final DateTime start = CheckInDateFormat.mondayOf(checkIn.date);
      if (weeks.isEmpty || weeks.last.start != start) {
        weeks.add(HistoryWeek(start: start, checkIns: [checkIn]));
      } else {
        weeks.last.checkIns.add(checkIn);
      }
    }
    return weeks;
  }

  List<DayMark?> weekOf(DateTime date) {
    final DateTime start = CheckInDateFormat.mondayOf(date);
    return [
      for (int day = 0; day < DateTime.daysPerWeek; day++)
        _markOn(DateTime(start.year, start.month, start.day + day)),
    ];
  }

  DayMark? _markOn(DateTime day) {
    for (final CheckIn checkIn in checkIns) {
      if (CheckInDateFormat.daysBetween(checkIn.date, day) == 0) {
        return DayMark.of(checkIn);
      }
    }
    return null;
  }

  HistoryState copyWith({
    bool? loading,
    String? Function()? loadError,
    List<CheckIn>? checkIns,
    HistoryFilter? filter,
  }) {
    return HistoryState(
      loading: loading ?? this.loading,
      loadError: loadError == null ? this.loadError : loadError(),
      checkIns: checkIns ?? this.checkIns,
      filter: filter ?? this.filter,
    );
  }
}

class HistoryViewModel extends Cubit<HistoryState> {
  final GetCheckInHistoryUseCase _getCheckInHistory;
  final String _olderAdultId;

  new({required this._getCheckInHistory, required this._olderAdultId})
    : super(const HistoryState());

  Future<void> load() async {
    emit(state.copyWith(loading: true, loadError: () => null));
    try {
      final List<CheckIn> checkIns = await _getCheckInHistory.execute(
        _olderAdultId,
        DateTime.now(),
      );
      emit(state.copyWith(loading: false, checkIns: checkIns));
    } catch (e) {
      emit(
        state.copyWith(loading: false, loadError: () => ErrorMessages.from(e)),
      );
    }
  }

  void selectFilter(HistoryFilter filter) {
    emit(state.copyWith(filter: filter));
  }
}
