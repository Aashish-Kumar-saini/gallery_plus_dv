import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/error/failures.dart';
import '../../domain/repositories/editor_repository.dart';

class EditorRepositoryImpl implements EditorRepository {
  @override
  Future<String> saveEditedImage(Uint8List compositedPngBytes) async {
    final decoded = img.decodePng(compositedPngBytes);
    if (decoded == null) {
      throw const StorageFailure('Unable to decode edited image.');
    }
    final jpegBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 92));
    final fileName = 'GalleryPlusDV_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final savedAsset = await PhotoManager.editor.saveImage(
      jpegBytes,
      filename: fileName,
      title: fileName,
    );
    final file = await savedAsset.file;
    return file?.path ?? savedAsset.title ?? fileName;
  }
}
