class WellbeingSuggestion {
  final String id;
  final String olderAdultId;
  final String message;
  final int consecutiveDays;
  final DateTime issuedAt;

  const new({
    required this.id,
    required this.olderAdultId,
    required this.message,
    required this.consecutiveDays,
    required this.issuedAt,
  });
}
