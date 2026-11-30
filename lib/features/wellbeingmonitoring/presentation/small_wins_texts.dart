import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/wellbeingmonitoring/domain/small_win.dart';

class SmallWinsTexts {
  final int goodDays;
  final String? count;
  final String? days;

  const new({required this.goodDays, this.count, this.days});

  static const String noGoodDays = 'Aún no hay días buenos esta semana.';

  factory SmallWinsTexts.of(List<SmallWin> smallWins, DateTime now) {
    final List<DateTime> days = [];
    for (final SmallWin smallWin in smallWins) {
      if (!days.contains(smallWin.day)) days.add(smallWin.day);
    }
    days.sort();
    if (days.isEmpty) return const SmallWinsTexts(goodDays: 0);
    final List<String> names = [
      for (final DateTime day in days)
        CheckInDateFormat.daysBetween(day, now) == 0
            ? 'hoy'
            : CheckInDateFormat.weekdays[day.weekday - 1],
    ];
    return SmallWinsTexts(
      goodDays: days.length,
      count: days.length == 1
          ? '1 día bueno esta semana'
          : '${days.length} días buenos esta semana',
      days: CheckInDateFormat.capitalize(_join(names)),
    );
  }

  static String _join(List<String> names) {
    if (names.length == 1) return names.first;
    return '${names.sublist(0, names.length - 1).join(', ')} y ${names.last}';
  }
}
