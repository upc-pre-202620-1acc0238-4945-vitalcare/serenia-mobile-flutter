import 'package:serenia_app/features/socialcompanionship/domain/photo_message.dart';

abstract class PhotoMessageRepository {
  Future<List<PhotoMessage>> getPhotoMessages(String careCircleId);
  Future<PhotoMessage> sendPhoto(String careCircleId, List<int> bytes);
}
