class MessageDateFormat {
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

  static const List<String> _shortMonths = [
    'ene.',
    'feb.',
    'mar.',
    'abr.',
    'may.',
    'jun.',
    'jul.',
    'ago.',
    'sept.',
    'oct.',
    'nov.',
    'dic.',
  ];

  static const List<String> _weekdays = [
    'lunes',
    'martes',
    'miércoles',
    'jueves',
    'viernes',
    'sábado',
    'domingo',
  ];

  static String time(DateTime date) {
    final int hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final String minute = date.minute.toString().padLeft(2, '0');
    final String meridiem = date.hour < 12 ? 'a. m.' : 'p. m.';
    return '$hour:$minute $meridiem';
  }

  static int _daysAgo(DateTime date, DateTime now) {
    final DateTime today = DateTime.utc(now.year, now.month, now.day);
    final DateTime day = DateTime.utc(date.year, date.month, date.day);
    return today.difference(day).inDays;
  }

  static String _capitalize(String text) {
    return text[0].toUpperCase() + text.substring(1);
  }

  static String audioWhen(DateTime date, DateTime now) {
    final int daysAgo = _daysAgo(date, now);
    final String at = time(date);
    if (daysAgo <= 0) return 'Hoy, $at';
    if (daysAgo == 1) return 'Ayer, $at';
    if (daysAgo < DateTime.daysPerWeek) {
      return '${_capitalize(_weekdays[date.weekday - 1])}, $at';
    }
    return '${date.day} de ${_months[date.month - 1]}, $at';
  }

  static String photoWhen(DateTime date, DateTime now) {
    final int daysAgo = _daysAgo(date, now);
    if (daysAgo <= 0) return 'hoy';
    if (daysAgo == 1) return 'ayer';
    if (daysAgo < DateTime.daysPerWeek) return _weekdays[date.weekday - 1];
    return '${date.day} ${_shortMonths[date.month - 1]}';
  }

  static String clock(Duration duration) {
    final int minutes = duration.inMinutes;
    final String seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
