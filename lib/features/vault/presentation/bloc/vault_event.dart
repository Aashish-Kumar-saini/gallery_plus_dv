import 'package:equatable/equatable.dart';
import '../../../gallery/domain/entities/media_item.dart';
import '../../domain/entities/vault_item.dart';

abstract class VaultEvent extends Equatable {
  const VaultEvent();

  @override
  List<Object?> get props => [];
}

class CheckVaultStatusRequested extends VaultEvent {
  const CheckVaultStatusRequested();
}

class SetupVaultPinRequested extends VaultEvent {
  const SetupVaultPinRequested(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

class UnlockWithPinRequested extends VaultEvent {
  const UnlockWithPinRequested(this.pin);

  final String pin;

  @override
  List<Object?> get props => [pin];
}

class UnlockWithBiometricsRequested extends VaultEvent {
  const UnlockWithBiometricsRequested();
}

class LockVaultRequested extends VaultEvent {
  const LockVaultRequested();
}

class LoadVaultItemsRequested extends VaultEvent {
  const LoadVaultItemsRequested();
}

class MoveToVaultRequested extends VaultEvent {
  const MoveToVaultRequested(this.items);

  final List<MediaItem> items;

  @override
  List<Object?> get props => [items];
}

class RestoreFromVaultRequested extends VaultEvent {
  const RestoreFromVaultRequested(this.item);

  final VaultItem item;

  @override
  List<Object?> get props => [item];
}

class DeleteVaultItemRequested extends VaultEvent {
  const DeleteVaultItemRequested(this.item);

  final VaultItem item;

  @override
  List<Object?> get props => [item];
}
