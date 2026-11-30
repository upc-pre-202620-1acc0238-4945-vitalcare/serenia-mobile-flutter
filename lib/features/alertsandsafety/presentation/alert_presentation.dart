import 'package:flutter/painting.dart';
import 'package:serenia_app/core/serenia_colors.dart';
import 'package:serenia_app/core/widgets/status_chip.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_status.dart';
import 'package:serenia_app/features/alertsandsafety/domain/alert_type.dart';
import 'package:serenia_app/features/alertsandsafety/domain/care_alert.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_date_format.dart';
import 'package:serenia_app/features/alertsandsafety/presentation/alert_people.dart';
import 'package:serenia_app/features/dailycheckin/domain/check_in.dart';
import 'package:serenia_app/features/dailycheckin/presentation/check_in_date_format.dart';

class TimelineStep {
  final String title;
  final DateTime at;
  final Color color;

  const new({required this.title, required this.at, required this.color});
}

extension AlertPresentation on CareAlert {
  bool get isEmergency => type == AlertType.emergency;

  String title(AlertPeople people) {
    return isEmergency
        ? '${people.olderAdultFirstName} pidió ayuda'
        : 'No respondió su pregunta del día';
  }

  String get typeLabel => isEmergency ? 'Pidió ayuda' : 'Sin responder';

  ChipTone get typeTone => isEmergency ? ChipTone.help : ChipTone.noAnswer;

  String get statusLabel {
    if (status.isResolved) return 'Resuelta';
    if (status.isAcknowledged) return 'Atendiendo';
    return 'Pendiente';
  }

  ChipTone get statusTone {
    if (status.isResolved) return ChipTone.done;
    if (status.isAcknowledged) return ChipTone.attending;
    return ChipTone.pending;
  }

  String _who(String? userId, AlertPeople people) {
    return people.firstNameOf(userId) ?? 'otro familiar';
  }

  String? ownerLine(AlertPeople people) {
    if (status.isResolved) {
      if (resolvedBy == null) return null;
      return people.isMe(resolvedBy)
          ? 'Resuelta por ti'
          : 'Resuelta por ${_who(resolvedBy, people)}';
    }
    if (status.isAcknowledged) {
      return people.isMe(acknowledgedBy)
          ? 'La estás atendiendo tú'
          : '${_capitalize(_who(acknowledgedBy, people))} la está atendiendo';
    }
    return null;
  }

  String description(DateTime now, CheckIn? checkIn) {
    final String when = AlertDateFormat.full(triggeredAt, now);
    if (isEmergency) return '$when Mantuvo presionado su botón de ayuda.';
    if (checkIn == null) {
      return '$when Pasó el tiempo de su pregunta del día sin respuesta.';
    }
    final String passed = CheckInDateFormat.passed(checkIn.answerWindow);
    return '$when ${CheckInDateFormat.capitalize(passed)} desde su pregunta '
        'de las ${AlertDateFormat.time(checkIn.scheduledFor)} sin respuesta.';
  }

  List<TimelineStep> timeline(AlertPeople people, CheckIn? checkIn) {
    final List<TimelineStep> steps = isEmergency
        ? _emergencySteps(people)
        : _inactivitySteps(people, checkIn);
    if (acknowledgedAt != null) {
      final bool me = people.isMe(acknowledgedBy);
      final String name = _who(acknowledgedBy, people);
      final String? othersKnow = people.alreadyKnowLine;
      final String attending = othersKnow == null
          ? 'Tú la estás atendiendo'
          : 'Tú la estás atendiendo · $othersKnow';
      final String title = status.isResolved
          ? (me ? 'Tú te encargaste' : '${_capitalize(name)} se encargó')
          : (me ? attending : '${_capitalize(name)} la está atendiendo');
      steps.add(
        TimelineStep(
          title: title,
          at: acknowledgedAt!,
          color: SereniaColors.teal700,
        ),
      );
    }
    if (resolvedAt != null) {
      steps.add(
        TimelineStep(
          title: ownerLine(people) ?? 'Resuelta',
          at: resolvedAt!,
          color: SereniaColors.verde600,
        ),
      );
    }
    return steps;
  }

  List<TimelineStep> _emergencySteps(AlertPeople people) {
    final bool notified =
        status == AlertStatus.dispatched ||
        status.isAcknowledged ||
        status.isResolved;
    return [
      TimelineStep(
        title: '${people.olderAdultFirstName} pidió ayuda',
        at: triggeredAt,
        color: SereniaColors.error,
      ),
      if (notified)
        TimelineStep(
          title: people.notifiedLine,
          at: triggeredAt,
          color: SereniaColors.neutro400,
        ),
    ];
  }

  List<TimelineStep> _inactivitySteps(AlertPeople people, CheckIn? checkIn) {
    final String noAnswer = checkIn == null
        ? 'Pasó el tiempo de su pregunta sin respuesta'
        : '${_capitalize(CheckInDateFormat.passed(checkIn.answerWindow))} '
              'sin respuesta';
    return [
      if (checkIn != null)
        TimelineStep(
          title:
              'Su pregunta era a las '
              '${AlertDateFormat.time(checkIn.scheduledFor)}',
          at: checkIn.scheduledFor,
          color: SereniaColors.neutro400,
        ),
      TimelineStep(
        title: '$noAnswer · ${_uncapitalize(people.notifiedLine)}',
        at: triggeredAt,
        color: SereniaColors.warning,
      ),
    ];
  }

  static String _capitalize(String text) {
    return text[0].toUpperCase() + text.substring(1);
  }

  static String _uncapitalize(String text) {
    return text[0].toLowerCase() + text.substring(1);
  }
}
