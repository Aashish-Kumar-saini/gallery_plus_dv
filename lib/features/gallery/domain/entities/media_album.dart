import 'package:equatable/equatable.dart';
import 'package:photo_manager/photo_manager.dart';
import 'media_item.dart';

/// Domain entity representing a device media folder/album.
class MediaAlbum extends Equatable {
  const MediaAlbum({
    required this.id,
    required this.name,
    required this.assetCount,
    this.isAll = false,
    this.coverItem,
    this.assetPathEntity,
  });

  final String id;
  final String name;
  final int assetCount;
  final bool isAll;
  final MediaItem? coverItem;
  final AssetPathEntity? assetPathEntity;

  @override
  List<Object?> get props => [id, name, assetCount, isAll, coverItem];
}
