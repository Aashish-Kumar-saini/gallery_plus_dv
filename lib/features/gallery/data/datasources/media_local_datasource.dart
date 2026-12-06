import 'package:photo_manager/photo_manager.dart';
import '../../../../core/services/permission_service.dart';
import '../../domain/entities/media_album.dart';
import '../../domain/entities/media_item.dart';

class MediaLocalDataSource {
  MediaLocalDataSource(this._permissionService);

  final MediaPermissionService _permissionService;

  Future<bool> ensurePermissions() => _permissionService.requestMediaPermissions();

  Future<List<MediaAlbum>> fetchAlbums() async {
    final paths = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      filterOption: FilterOptionGroup(
        orders: [
          const OrderOption(type: OrderOptionType.createDate, asc: false),
        ],
      ),
    );

    final albums = <MediaAlbum>[];
    for (final path in paths) {
      final count = await path.assetCountAsync;
      if (count == 0) continue;

      final coverAssets = await path.getAssetListPaged(page: 0, size: 1);
      final coverItem =
          coverAssets.isNotEmpty ? _mapAsset(coverAssets.first, path.id) : null;

      albums.add(
        MediaAlbum(
          id: path.id,
          name: path.isAll ? 'All Media' : path.name,
          assetCount: count,
          isAll: path.isAll,
          coverItem: coverItem,
          assetPathEntity: path,
        ),
      );
    }
    return albums;
  }

  Future<List<MediaItem>> fetchMediaItems({
    MediaAlbum? album,
    int page = 0,
    int pageSize = 200,
  }) async {
    AssetPathEntity? targetPath = album?.assetPathEntity;

    if (targetPath == null) {
      final paths = await PhotoManager.getAssetPathList(
        type: RequestType.common,
        onlyAll: true,
        filterOption: FilterOptionGroup(
          orders: [
            const OrderOption(type: OrderOptionType.createDate, asc: false),
          ],
        ),
      );
      if (paths.isEmpty) return const [];
      targetPath = paths.first;
    }

    final assets = await targetPath.getAssetListPaged(
      page: page,
      size: pageSize,
    );

    return assets
        .where(
          (a) => a.type == AssetType.image || a.type == AssetType.video,
        )
        .map((a) => _mapAsset(a, targetPath!.id))
        .toList();
  }

  Future<List<String>> deleteMediaIds(List<String> ids) async {
    if (ids.isEmpty) return const [];
    return PhotoManager.editor.deleteWithIds(ids);
  }

  MediaItem _mapAsset(AssetEntity entity, String albumId) {
    return MediaItem(
      id: entity.id,
      title: entity.title ?? 'Media_${entity.id}',
      type: entity.type == AssetType.video ? MediaType.video : MediaType.image,
      createdAt: entity.createDateTime,
      modifiedAt: entity.modifiedDateTime,
      width: entity.width,
      height: entity.height,
      durationSeconds: entity.duration,
      albumId: albumId,
      mimeType: entity.mimeType,
      assetEntity: entity,
    );
  }
}
