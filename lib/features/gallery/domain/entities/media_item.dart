import 'dart:typed_data';
import 'package:equatable/equatable.dart';
import 'package:photo_manager/photo_manager.dart';

enum MediaType { image, video }

/// Domain entity representing a photo or video asset in the device gallery.
class MediaItem extends Equatable {
  const MediaItem({
    required this.id,
    required this.title,
    required this.type,
    required this.createdAt,
    required this.modifiedAt,
    required this.width,
    required this.height,
    required this.durationSeconds,
    this.albumId,
    this.mimeType,
    this.assetEntity,
  });

  final String id;
  final String title;
  final MediaType type;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final int width;
  final int height;
  final int durationSeconds;
  final String? albumId;
  final String? mimeType;
  final AssetEntity? assetEntity;

  bool get isVideo => type == MediaType.video;
  bool get isImage => type == MediaType.image;

  Future<String?> getFilePath() async {
    final file = await assetEntity?.file;
    return file?.path;
  }

  Future<Uint8List?> getThumbnail({int size = 300}) async {
    return assetEntity?.thumbnailDataWithSize(
      ThumbnailSize.square(size),
      quality: 85,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        type,
        createdAt,
        modifiedAt,
        width,
        height,
        durationSeconds,
        albumId,
        mimeType,
      ];
}
