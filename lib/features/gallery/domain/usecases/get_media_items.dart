import '../entities/media_album.dart';
import '../entities/media_item.dart';
import '../repositories/gallery_repository.dart';

class GetMediaItems {
  const GetMediaItems(this._repository);

  final GalleryRepository _repository;

  Future<List<MediaItem>> call({
    MediaAlbum? album,
    int page = 0,
    int pageSize = 200,
  }) {
    return _repository.getMediaItems(
      album: album,
      page: page,
      pageSize: pageSize,
    );
  }
}
