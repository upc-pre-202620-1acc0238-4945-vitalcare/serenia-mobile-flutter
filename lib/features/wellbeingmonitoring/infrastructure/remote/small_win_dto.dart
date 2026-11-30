class SmallWinDto {
  final String id;
  final String olderAdultId;
  final String checkInId;
  final String description;
  final String recordedAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.checkInId,
    required this.description,
    required this.recordedAt,
  });

  factory SmallWinDto.fromJson(Map<String, dynamic> json) {
    return SmallWinDto(
      id: json['id'],
      olderAdultId: json['olderAdultId'],
      checkInId: json['checkInId'],
      description: json['description'] ?? '',
      recordedAt: json['recordedAt'],
    );
  }
}
