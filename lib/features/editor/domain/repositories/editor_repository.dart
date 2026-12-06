import 'dart:typed_data';

abstract class EditorRepository {
  Future<String> saveEditedImage(Uint8List compositedPngBytes);
}
