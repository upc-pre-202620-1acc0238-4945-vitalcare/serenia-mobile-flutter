class WellbeingSuggestionDto {
  final String id;
  final String olderAdultId;
  final String patternId;
  final String message;
  final String status;
  final String issuedAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.patternId,
    required this.message,
    required this.status,
    required this.issuedAt,
  });

  factory WellbeingSuggestionDto.fromJson(Map<String, dynamic> json) {
    return WellbeingSuggestionDto(
      id: json['id'],
      olderAdultId: json['olderAdultId'],
      patternId: json['patternId'],
      message: json['message'] ?? '',
      status: json['status'],
      issuedAt: json['issuedAt'],
    );
  }
}
