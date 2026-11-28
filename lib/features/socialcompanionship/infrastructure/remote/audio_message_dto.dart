class AudioMessageDto {
  final String id;
  final String careCircleId;
  final String senderId;
  final String status;
  final int durationSeconds;
  final String mediaUrl;
  final String createdAt;
  final String? sentAt;
  final bool played;

  const new({
    required this.id,
    required this.careCircleId,
    required this.senderId,
    required this.status,
    required this.durationSeconds,
    required this.mediaUrl,
    required this.createdAt,
    required this.sentAt,
    required this.played,
  });

  factory AudioMessageDto.fromJson(Map<String, dynamic> json) {
    return AudioMessageDto(
      id: json['id'],
      careCircleId: json['careCircleId'],
      senderId: json['senderId'],
      status: json['status'],
      durationSeconds: json['durationSeconds'],
      mediaUrl: json['mediaUrl'],
      createdAt: json['createdAt'],
      sentAt: json['sentAt'],
      played: json['played'] ?? false,
    );
  }
}
