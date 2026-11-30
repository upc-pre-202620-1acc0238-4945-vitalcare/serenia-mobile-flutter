import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';

class CheckInTexts {
  final String title;
  final String body;
  final String? question;

  const new({required this.title, required this.body, this.question});

  static CheckInTexts today(CheckIn? checkIn, DateTime now) {
    if (checkIn == null) {
      return const CheckInTexts(
        title: 'Aún no responde',
        body: 'Hoy todavía no le llega su pregunta del día.',
      );
    }
    final String askedAt = CheckInDateFormat.time(checkIn.scheduledFor);
    switch (DayMark.of(checkIn)) {
      case DayMark.waiting:
        final String verb = now.isBefore(checkIn.scheduledFor) ? 'es' : 'fue';
        final String deadline = CheckInDateFormat.time(checkIn.deadlineAt);
        return CheckInTexts(
          title: 'Aún no responde',
          body:
              'Su pregunta $verb a las $askedAt. Si a las $deadline no '
              'responde, te avisaremos.',
        );
      case DayMark.skipped:
        return const CheckInTexts(
          title: 'Hoy prefirió no responder',
          body: 'Pausó sus preguntas por hoy. No se enviará alerta.',
        );
      case DayMark.missed:
        return CheckInTexts(
          title: 'Aún no responde',
          body:
              '${CheckInDateFormat.capitalize(CheckInDateFormat.passed(checkIn.answerWindow))} '
              'desde su pregunta de las $askedAt.',
        );
      case DayMark.veryWell || DayMark.soSo || DayMark.notWell:
        return CheckInTexts(
          title: checkIn.mood!.label,
          body: 'Respondió hoy a las ${_answeredAt(checkIn)}',
          question: checkIn.question,
        );
    }
  }

  static CheckInTexts detail(CheckIn checkIn) {
    final String askedAt = CheckInDateFormat.time(checkIn.scheduledFor);
    switch (DayMark.of(checkIn)) {
      case DayMark.skipped:
        return const CheckInTexts(
          title: 'Prefirió no responder',
          body: 'Pausó sus preguntas ese día. No se envió alerta.',
        );
      case DayMark.missed || DayMark.waiting:
        return CheckInTexts(
          title: 'Sin responder',
          body:
              'Su pregunta era a las $askedAt. '
              '${CheckInDateFormat.capitalize(CheckInDateFormat.passed(checkIn.answerWindow))} '
              'sin respuesta y se avisó a la familia.',
          question: checkIn.question,
        );
      case DayMark.veryWell || DayMark.soSo || DayMark.notWell:
        return CheckInTexts(
          title: checkIn.mood!.label,
          body: 'Respondió a las ${_answeredAt(checkIn)}',
          question: checkIn.question,
        );
    }
  }

  static CheckInTexts historyRow(CheckIn checkIn, DateTime now) {
    final String day = CheckInDateFormat.historyDay(checkIn.date, now);
    switch (DayMark.of(checkIn)) {
      case DayMark.skipped:
        return CheckInTexts(
          title: 'Prefirió no responder',
          body: '$day · pausó sus preguntas',
        );
      case DayMark.missed || DayMark.waiting:
        return CheckInTexts(
          title: 'Sin responder',
          body: '$day · se avisó a la familia',
        );
      case DayMark.veryWell || DayMark.soSo || DayMark.notWell:
        return CheckInTexts(
          title: checkIn.mood!.label,
          body: '$day · ${_answeredAt(checkIn)}',
        );
    }
  }

  static String _answeredAt(CheckIn checkIn) {
    return CheckInDateFormat.time(checkIn.answeredAt ?? checkIn.scheduledFor);
  }
}
