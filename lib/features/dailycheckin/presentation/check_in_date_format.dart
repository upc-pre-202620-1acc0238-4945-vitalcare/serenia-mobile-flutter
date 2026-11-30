class CheckInDateFormat {
  static const List<String> _months = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  static const List<String> weekdays = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static const List<String> weekdayLetters = [
    'L',
    'M',
    'M',
    'J',
    'V',
    'S',
    'D',
  ];

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime mondayOf(DateTime date) {
    return DateTime(date.year, date.month, date.day - (date.weekday - 1));
  }

  static int daysBetween(DateTime from, DateTime to) {
    final DateTime start = DateTime.utc(from.year, from.month, from.day);
    final DateTime end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }

  static String capitalize(String text) {
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }

  static String time(DateTime date) {
    final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final String minute = date.minute.toString().padLeft(2, '0');
    final String meridiem = date.hour < 12 ? 'a. m.' : 'p. m.';
    return '$hour:$minute $meridiem';
  }

  static String longDate(DateTime date) {
    final String weekday = weekdays[date.weekday - 1];
    return capitalize('$weekday ${date.day} de ${_months[date.month - 1]}');
  }

  static String historyDay(DateTime date, DateTime now) {
    final String day = '${weekdays[date.weekday - 1]} ${date.day}';
    final int daysAgo = daysBetween(date, now);
    if (daysAgo == 0) return 'Hoy, $day';
    if (daysAgo == 1) return 'Ayer, $day';
    return capitalize(day);
  }

  static String weekTitle(DateTime weekStart, DateTime now) {
    final int weeksAgo =
        daysBetween(weekStart, mondayOf(now)) ~/ DateTime.daysPerWeek;
    if (weeksAgo == 0) return 'Esta semana';
    if (weeksAgo == 1) return 'Semana pasada';
    return 'Semana del ${weekStart.day} de ${_months[weekStart.month - 1]}';
  }

  static String window(Duration duration) {
    final int minutes = duration.inMinutes;
    if (minutes > 0 && minutes % 60 == 0) {
      final int hours = minutes ~/ 60;
      return hours == 1 ? 'una hora' : '$hours horas';
    }
    return '$minutes minutos';
  }

  static String passed(Duration duration) {
    final String window = CheckInDateFormat.window(duration);
    return window == 'una hora' ? 'pasó $window' : 'pasaron $window';
  }
}
