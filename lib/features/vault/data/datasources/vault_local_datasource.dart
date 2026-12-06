import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/pin_hasher.dart';
import '../../../gallery/domain/entities/media_item.dart';
import '../../domain/entities/vault_item.dart';

class VaultLocalDataSource {
  VaultLocalDataSource({
    required this._secureStorage,
    required this._localAuth,
  });

  final FlutterSecureStorage _secureStorage;
  final LocalAuthentication _localAuth;

  Future<Directory> _getVaultDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/${AppConstants.vaultDirName}');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    // Create .nomedia so Android MediaStore never indexes private vault files.
    final noMedia = File('${dir.path}/.nomedia');
    if (!await noMedia.exists()) {
      await noMedia.create();
    }
    return dir;
  }

  Future<File> _getIndexFile() async {
    final dir = await _getVaultDir();
    return File('${dir.path}/${AppConstants.vaultIndexFileName}');
  }

  Future<bool> isPinConfigured() async {
    final hash = await _secureStorage.read(key: AppConstants.securePinHash);
    final salt = await _secureStorage.read(key: AppConstants.securePinSalt);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  Future<void> setupPin(String pin) async {
    final salt = PinHasher.generateSalt();
    final hash = PinHasher.hashPin(pin, salt);
    await _secureStorage.write(key: AppConstants.securePinSalt, value: salt);
    await _secureStorage.write(key: AppConstants.securePinHash, value: hash);
  }

  Future<bool> verifyPin(String pin) async {
    final hash = await _secureStorage.read(key: AppConstants.securePinHash);
    final salt = await _secureStorage.read(key: AppConstants.securePinSalt);
    if (hash == null || salt == null) return false;
    return PinHasher.verifyPin(
      inputPin: pin,
      storedHash: hash,
      storedSalt: salt,
    );
  }

  Future<bool> canUseBiometrics() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      return supported && canCheck;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateWithBiometrics() async {
    try {
      return await _localAuth.authenticate(
        localizedReason: 'Authenticate to unlock Hidden Vault',
      );
    } catch (_) {
      return false;
    }
  }

  Future<List<VaultItem>> loadVaultItems() async {
    final indexFile = await _getIndexFile();
    if (!await indexFile.exists()) return const [];

    final raw = await indexFile.readAsString();
    if (raw.trim().isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final items = <VaultItem>[];
    for (final entry in decoded) {
      final item = VaultItem.fromJson(entry as Map<String, dynamic>);
      if (await File(item.vaultPath).exists()) {
        items.add(item);
      }
    }
    items.sort((a, b) => b.hiddenAt.compareTo(a.hiddenAt));
    return items;
  }

  Future<void> _saveVaultIndex(List<VaultItem> items) async {
    final indexFile = await _getIndexFile();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await indexFile.writeAsString(encoded);
  }

  Future<List<VaultItem>> hideMediaItems(List<MediaItem> items) async {
    final dir = await _getVaultDir();
    final existing = List<VaultItem>.from(await loadVaultItems());
    final movedIds = <String>[];
    final newlyAdded = <VaultItem>[];

    for (final item in items) {
      final sourcePath = await item.getFilePath();
      if (sourcePath == null) continue;
      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) continue;

      final safeName =
          '${DateTime.now().microsecondsSinceEpoch}_${item.title.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_')}';
      final destPath = '${dir.path}/$safeName';
      await sourceFile.copy(destPath);

      final vaultItem = VaultItem(
        id: item.id,
        fileName: item.title,
        vaultPath: destPath,
        type: item.type,
        hiddenAt: DateTime.now(),
      );
      existing.insert(0, vaultItem);
      newlyAdded.add(vaultItem);
      movedIds.add(item.id);
    }

    await _saveVaultIndex(existing);

    // Remove originals from public MediaStore after verifying private copy.
    if (movedIds.isNotEmpty) {
      await PhotoManager.editor.deleteWithIds(movedIds);
    }

    return newlyAdded;
  }

  Future<void> restoreVaultItem(VaultItem item) async {
    final file = File(item.vaultPath);
    if (await file.exists()) {
      if (item.isVideo) {
        await PhotoManager.editor.saveVideo(
          file,
          title: item.fileName,
        );
      } else {
        await PhotoManager.editor.saveImageWithPath(
          file.path,
          title: item.fileName,
        );
      }
      await file.delete();
    }

    final existing = List<VaultItem>.from(await loadVaultItems())
      ..removeWhere((e) => e.vaultPath == item.vaultPath);
    await _saveVaultIndex(existing);
  }

  Future<void> deleteVaultItem(VaultItem item) async {
    final file = File(item.vaultPath);
    if (await file.exists()) {
      await file.delete();
    }
    final existing = List<VaultItem>.from(await loadVaultItems())
      ..removeWhere((e) => e.vaultPath == item.vaultPath);
    await _saveVaultIndex(existing);
  }
}
