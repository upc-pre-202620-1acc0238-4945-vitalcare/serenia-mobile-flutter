class PhotoMessage {
  final String id;
  final String careCircleId;
  final String senderId;
  final String mediaUrl;
  final DateTime sentAt;
  final bool viewed;

  const new({
    required this.id,
    required this.careCircleId,
    required this.senderId,
    required this.mediaUrl,
    required this.sentAt,
    required this.viewed,
  });
}
