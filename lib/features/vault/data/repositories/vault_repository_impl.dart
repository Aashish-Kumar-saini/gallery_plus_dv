import '../../../gallery/domain/entities/media_item.dart';
import '../../domain/entities/vault_item.dart';
import '../../domain/repositories/vault_repository.dart';
import '../datasources/vault_local_datasource.dart';

class VaultRepositoryImpl implements VaultRepository {
  VaultRepositoryImpl(this._dataSource);

  final VaultLocalDataSource _dataSource;

  @override
  Future<bool> isPinConfigured() => _dataSource.isPinConfigured();

  @override
  Future<void> setupPin(String pin) => _dataSource.setupPin(pin);

  @override
  Future<bool> verifyPin(String pin) => _dataSource.verifyPin(pin);

  @override
  Future<bool> canUseBiometrics() => _dataSource.canUseBiometrics();

  @override
  Future<bool> authenticateWithBiometrics() =>
      _dataSource.authenticateWithBiometrics();

  @override
  Future<List<VaultItem>> getVaultItems() => _dataSource.loadVaultItems();

  @override
  Future<List<VaultItem>> hideMediaItems(List<MediaItem> items) =>
      _dataSource.hideMediaItems(items);

  @override
  Future<void> restoreVaultItem(VaultItem item) =>
      _dataSource.restoreVaultItem(item);

  @override
  Future<void> deleteVaultItem(VaultItem item) =>
      _dataSource.deleteVaultItem(item);
}
