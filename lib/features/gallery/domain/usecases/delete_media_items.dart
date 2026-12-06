import '../repositories/gallery_repository.dart';

class DeleteMediaItems {
  const DeleteMediaItems(this._repository);

  final GalleryRepository _repository;

  Future<List<String>> call(List<String> ids) =>
      _repository.deleteMediaItems(ids);
}
