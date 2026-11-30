import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

class MessagePhotoPicker {
  static const double _maxSide = 1600;
  static const int _quality = 85;

  static Future<Uint8List?> pickFromGallery() async {
    final XFile? file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: _maxSide,
      maxHeight: _maxSide,
      imageQuality: _quality,
    );
    return file?.readAsBytes();
  }
}
