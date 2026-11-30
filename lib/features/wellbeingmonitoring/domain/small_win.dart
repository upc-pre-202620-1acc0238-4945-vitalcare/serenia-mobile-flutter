class SmallWin {
  final String id;
  final String olderAdultId;
  final String checkInId;
  final String description;
  final DateTime recordedAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.checkInId,
    required this.description,
    required this.recordedAt,
  });

  DateTime get day =>
      DateTime(recordedAt.year, recordedAt.month, recordedAt.day);
}
