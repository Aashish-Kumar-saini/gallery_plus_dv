import '../../../gallery/domain/entities/media_item.dart';
import '../entities/vault_item.dart';

abstract class VaultRepository {
  Future<bool> isPinConfigured();
  Future<void> setupPin(String pin);
  Future<bool> verifyPin(String pin);
  Future<bool> canUseBiometrics();
  Future<bool> authenticateWithBiometrics();
  Future<List<VaultItem>> getVaultItems();
  Future<List<VaultItem>> hideMediaItems(List<MediaItem> items);
  Future<void> restoreVaultItem(VaultItem item);
  Future<void> deleteVaultItem(VaultItem item);
}
