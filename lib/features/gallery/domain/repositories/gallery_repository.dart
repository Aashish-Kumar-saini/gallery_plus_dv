import '../entities/media_album.dart';
import '../entities/media_item.dart';

abstract class GalleryRepository {
  Future<bool> ensurePermissions();
  Future<List<MediaAlbum>> getAlbums();
  Future<List<MediaItem>> getMediaItems({
    MediaAlbum? album,
    int page = 0,
    int pageSize = 200,
  });
  Future<List<String>> deleteMediaItems(List<String> ids);
}
