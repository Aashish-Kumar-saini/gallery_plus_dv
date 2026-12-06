import '../entities/media_album.dart';
import '../repositories/gallery_repository.dart';

class GetAlbums {
  const GetAlbums(this._repository);

  final GalleryRepository _repository;

  Future<List<MediaAlbum>> call() => _repository.getAlbums();
}
