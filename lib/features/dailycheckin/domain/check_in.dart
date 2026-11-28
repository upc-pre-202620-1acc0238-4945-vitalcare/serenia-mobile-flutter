import 'package:serenia_app/features/dailycheckin/domain/check_in_status.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';

class CheckIn {
  final String id;
  final String olderAdultId;
  final DateTime date;
  final String question;
  final DateTime scheduledFor;
  final DateTime deadlineAt;
  final CheckInStatus status;
  final bool paused;
  final Mood? mood;
  final DateTime? answeredAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.date,
    required this.question,
    required this.scheduledFor,
    required this.deadlineAt,
    required this.status,
    required this.paused,
    this.mood,
    this.answeredAt,
  });

  bool get isAnswered => status == CheckInStatus.answered && mood != null;

  bool get isSkipped {
    return status == CheckInStatus.skipped ||
        (status == CheckInStatus.pending && paused);
  }

  bool get isMissed => status == CheckInStatus.missed;

  bool get isWaiting => status == CheckInStatus.pending && !paused;

  Duration get answerWindow => deadlineAt.difference(scheduledFor);
}
