class CheckInDto {
  final String id;
  final String olderAdultId;
  final String checkDate;
  final String? questionText;
  final String scheduledFor;
  final String deadlineAt;
  final String status;
  final bool paused;
  final String? mood;
  final String? answeredAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.checkDate,
    required this.questionText,
    required this.scheduledFor,
    required this.deadlineAt,
    required this.status,
    required this.paused,
    required this.mood,
    required this.answeredAt,
  });

  factory CheckInDto.fromJson(Map<String, dynamic> json) {
    return CheckInDto(
      id: json['id'],
      olderAdultId: json['olderAdultId'],
      checkDate: json['checkDate'],
      questionText: json['questionText'],
      scheduledFor: json['scheduledFor'],
      deadlineAt: json['deadlineAt'],
      status: json['status'],
      paused: json['paused'] ?? false,
      mood: json['mood'],
      answeredAt: json['answeredAt'],
    );
  }
}
