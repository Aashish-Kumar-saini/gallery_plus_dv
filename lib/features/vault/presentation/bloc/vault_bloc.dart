import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/crashlytics_service.dart';
import '../../domain/repositories/vault_repository.dart';
import 'vault_event.dart';
import 'vault_state.dart';

class VaultBloc extends Bloc<VaultEvent, VaultState> {
  VaultBloc({
    required this._repository,
    required this._analytics,
    required this._crashlytics,
  })  : super(const VaultState()) {
    on<CheckVaultStatusRequested>(_onCheckStatus);
    on<SetupVaultPinRequested>(_onSetupPin);
    on<UnlockWithPinRequested>(_onUnlockWithPin);
    on<UnlockWithBiometricsRequested>(_onUnlockWithBiometrics);
    on<LockVaultRequested>(_onLockVault);
    on<LoadVaultItemsRequested>(_onLoadVaultItems);
    on<MoveToVaultRequested>(_onMoveToVault);
    on<RestoreFromVaultRequested>(_onRestoreFromVault);
    on<DeleteVaultItemRequested>(_onDeleteVaultItem);
  }

  final VaultRepository _repository;
  final AnalyticsService _analytics;
  final CrashlyticsService _crashlytics;

  Future<void> _onCheckStatus(
    CheckVaultStatusRequested event,
    Emitter<VaultState> emit,
  ) async {
    emit(state.copyWith(status: VaultStatus.loading, clearError: true));
    try {
      final hasPin = await _repository.isPinConfigured();
      final bioAvailable = await _repository.canUseBiometrics();
      emit(
        state.copyWith(
          status: hasPin ? VaultStatus.locked : VaultStatus.needsSetup,
          biometricsAvailable: bioAvailable,
          clearError: true,
        ),
      );
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onCheckStatus',
      );
      emit(
        state.copyWith(
          status: VaultStatus.locked,
          errorMessage: 'Unable to check vault status.',
        ),
      );
    }
  }

  Future<void> _onSetupPin(
    SetupVaultPinRequested event,
    Emitter<VaultState> emit,
  ) async {
    if (event.pin.length < 4) {
      emit(state.copyWith(errorMessage: 'PIN must be at least 4 digits.'));
      return;
    }
    try {
      await _repository.setupPin(event.pin);
      final items = await _repository.getVaultItems();
      emit(
        state.copyWith(
          status: VaultStatus.unlocked,
          items: items,
          clearError: true,
          feedbackMessage: 'Vault PIN configured.',
        ),
      );
      await _analytics.logVaultUnlocked(method: 'pin_setup');
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onSetupPin',
      );
      emit(state.copyWith(errorMessage: 'Failed to save PIN.'));
    }
  }

  Future<void> _onUnlockWithPin(
    UnlockWithPinRequested event,
    Emitter<VaultState> emit,
  ) async {
    try {
      final valid = await _repository.verifyPin(event.pin);
      if (!valid) {
        emit(state.copyWith(errorMessage: 'Incorrect PIN. Please try again.'));
        return;
      }
      final items = await _repository.getVaultItems();
      emit(
        state.copyWith(
          status: VaultStatus.unlocked,
          items: items,
          clearError: true,
        ),
      );
      await _analytics.logVaultUnlocked(method: 'pin');
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onUnlockWithPin',
      );
      emit(state.copyWith(errorMessage: 'Verification failed.'));
    }
  }

  Future<void> _onUnlockWithBiometrics(
    UnlockWithBiometricsRequested event,
    Emitter<VaultState> emit,
  ) async {
    try {
      final success = await _repository.authenticateWithBiometrics();
      if (!success) {
        emit(state.copyWith(errorMessage: 'Biometric authentication cancelled.'));
        return;
      }
      final items = await _repository.getVaultItems();
      emit(
        state.copyWith(
          status: VaultStatus.unlocked,
          items: items,
          clearError: true,
        ),
      );
      await _analytics.logVaultUnlocked(method: 'biometric');
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onUnlockWithBiometrics',
      );
      emit(state.copyWith(errorMessage: 'Biometric unlock unavailable.'));
    }
  }

  void _onLockVault(
    LockVaultRequested event,
    Emitter<VaultState> emit,
  ) {
    emit(
      state.copyWith(
        status: VaultStatus.locked,
        items: const [],
        clearError: true,
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onLoadVaultItems(
    LoadVaultItemsRequested event,
    Emitter<VaultState> emit,
  ) async {
    try {
      final items = await _repository.getVaultItems();
      emit(state.copyWith(items: items, clearError: true));
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onLoadVaultItems',
      );
      emit(state.copyWith(errorMessage: 'Failed to load hidden items.'));
    }
  }

  Future<void> _onMoveToVault(
    MoveToVaultRequested event,
    Emitter<VaultState> emit,
  ) async {
    if (event.items.isEmpty) return;
    try {
      final moved = await _repository.hideMediaItems(event.items);
      final updated = await _repository.getVaultItems();
      emit(
        state.copyWith(
          items: updated,
          feedbackMessage: 'Moved ${moved.length} item(s) to Hidden Vault.',
          clearError: true,
        ),
      );
      await _analytics.logVaultItemsMoved(count: moved.length);
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onMoveToVault',
      );
      emit(state.copyWith(errorMessage: 'Failed to move media to vault.'));
    }
  }

  Future<void> _onRestoreFromVault(
    RestoreFromVaultRequested event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _repository.restoreVaultItem(event.item);
      final updated = await _repository.getVaultItems();
      emit(
        state.copyWith(
          items: updated,
          feedbackMessage: 'Restored "${event.item.fileName}" to Gallery.',
          clearError: true,
        ),
      );
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onRestoreFromVault',
      );
      emit(state.copyWith(errorMessage: 'Failed to restore item.'));
    }
  }

  Future<void> _onDeleteVaultItem(
    DeleteVaultItemRequested event,
    Emitter<VaultState> emit,
  ) async {
    try {
      await _repository.deleteVaultItem(event.item);
      final updated = await _repository.getVaultItems();
      emit(
        state.copyWith(
          items: updated,
          feedbackMessage: 'Permanently deleted from Vault.',
          clearError: true,
        ),
      );
    } catch (e, stack) {
      await _crashlytics.recordNonFatalError(
        e,
        stack,
        reason: 'VaultBloc._onDeleteVaultItem',
      );
      emit(state.copyWith(errorMessage: 'Failed to delete vault item.'));
    }
  }
}
