class PhotoMessageDto {
  final String id;
  final String careCircleId;
  final String senderId;
  final String status;
  final String mediaUrl;
  final String createdAt;
  final String? sentAt;
  final bool viewed;

  const new({
    required this.id,
    required this.careCircleId,
    required this.senderId,
    required this.status,
    required this.mediaUrl,
    required this.createdAt,
    required this.sentAt,
    required this.viewed,
  });

  factory PhotoMessageDto.fromJson(Map<String, dynamic> json) {
    return PhotoMessageDto(
      id: json['id'],
      careCircleId: json['careCircleId'],
      senderId: json['senderId'],
      status: json['status'],
      mediaUrl: json['mediaUrl'],
      createdAt: json['createdAt'],
      sentAt: json['sentAt'],
      viewed: json['viewed'] ?? false,
    );
  }
}
