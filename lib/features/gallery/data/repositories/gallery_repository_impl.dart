import '../../domain/entities/media_album.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../datasources/media_local_datasource.dart';

class GalleryRepositoryImpl implements GalleryRepository {
  GalleryRepositoryImpl(this._localDataSource);

  final MediaLocalDataSource _localDataSource;

  @override
  Future<bool> ensurePermissions() => _localDataSource.ensurePermissions();

  @override
  Future<List<MediaAlbum>> getAlbums() => _localDataSource.fetchAlbums();

  @override
  Future<List<MediaItem>> getMediaItems({
    MediaAlbum? album,
    int page = 0,
    int pageSize = 200,
  }) {
    return _localDataSource.fetchMediaItems(
      album: album,
      page: page,
      pageSize: pageSize,
    );
  }

  @override
  Future<List<String>> deleteMediaItems(List<String> ids) =>
      _localDataSource.deleteMediaIds(ids);
}
