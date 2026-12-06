import 'package:equatable/equatable.dart';
import '../../domain/entities/vault_item.dart';

enum VaultStatus {
  initial,
  loading,
  needsSetup,
  locked,
  unlocked,
}

class VaultState extends Equatable {
  const VaultState({
    this.status = VaultStatus.initial,
    this.items = const [],
    this.biometricsAvailable = false,
    this.errorMessage,
    this.feedbackMessage,
  });

  final VaultStatus status;
  final List<VaultItem> items;
  final bool biometricsAvailable;
  final String? errorMessage;
  final String? feedbackMessage;

  VaultState copyWith({
    VaultStatus? status,
    List<VaultItem>? items,
    bool? biometricsAvailable,
    String? errorMessage,
    bool clearError = false,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return VaultState(
      status: status ?? this.status,
      items: items ?? this.items,
      biometricsAvailable: biometricsAvailable ?? this.biometricsAvailable,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        biometricsAvailable,
        errorMessage,
        feedbackMessage,
      ];
}
