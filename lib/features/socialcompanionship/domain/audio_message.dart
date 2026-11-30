class AudioMessage {
  final String id;
  final String careCircleId;
  final String senderId;
  final Duration duration;
  final String mediaUrl;
  final DateTime sentAt;
  final bool played;

  const new({
    required this.id,
    required this.careCircleId,
    required this.senderId,
    required this.duration,
    required this.mediaUrl,
    required this.sentAt,
    required this.played,
  });

  AudioMessage markAsPlayed() {
    return AudioMessage(
      id: id,
      careCircleId: careCircleId,
      senderId: senderId,
      duration: duration,
      mediaUrl: mediaUrl,
      sentAt: sentAt,
      played: true,
    );
  }
}
