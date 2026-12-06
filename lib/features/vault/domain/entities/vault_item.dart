import 'package:equatable/equatable.dart';
import '../../../gallery/domain/entities/media_item.dart';

/// Represents a media file stored in the app-private Hidden Vault.
class VaultItem extends Equatable {
  const VaultItem({
    required this.id,
    required this.fileName,
    required this.vaultPath,
    required this.type,
    required this.hiddenAt,
  });

  final String id;
  final String fileName;
  final String vaultPath;
  final MediaType type;
  final DateTime hiddenAt;

  bool get isVideo => type == MediaType.video;
  bool get isImage => type == MediaType.image;

  factory VaultItem.fromJson(Map<String, dynamic> json) {
    return VaultItem(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      vaultPath: json['vaultPath'] as String,
      type: (json['type'] as String) == 'video'
          ? MediaType.video
          : MediaType.image,
      hiddenAt: DateTime.parse(json['hiddenAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'fileName': fileName,
      'vaultPath': vaultPath,
      'type': type.name,
      'hiddenAt': hiddenAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, fileName, vaultPath, type, hiddenAt];
}
